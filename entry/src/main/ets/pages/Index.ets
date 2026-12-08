import { common } from '@kit.AbilityKit';
import { RustCoreBridge } from '../native/RustCoreBridge';
import { OfflineActivityBundle, OfflineBundleStore, OfflineLevelEntry } from '../core/OfflineBundleStore';

PersistentStorage.persistProp('fungame_currentOrderIndex', 1);
PersistentStorage.persistProp('fungame_earnedCoins', 0);
PersistentStorage.persistProp('fungame_activityCompleted', false);

@Entry
@Component
struct Index {
  @State private gameCount: number = 0;
  @State private statusText: string = '正在加载 Rust 原生游戏核心...';
  @State private bundle: OfflineActivityBundle | null = null;
  @StorageLink('fungame_currentOrderIndex') currentOrderIndex: number = 1;
  @StorageLink('fungame_earnedCoins') earnedCoins: number = 0;
  @StorageLink('fungame_activityCompleted') activityCompleted: boolean = false;
  @State private activeLevel: OfflineLevelEntry | null = null;
  @State private activeHandle: number = 0;
  @State private snapshotSummary: string = '';
  @State private rollbackNotice: string = '';
  @State private lastScore: number = 0;

  aboutToAppear(): void {
    try {
      const ids = RustCoreBridge.supportedGameIds();
      this.gameCount = ids.length;
      this.statusText = `Rust 原生内核就绪 · 已装载 ${ids.length} 款离线玩法`;
    } catch (err) {
      this.statusText = `内核等待 libfungame_core.so 链接: ${String(err)}`;
    }
    const ctx = getContext(this) as common.UIAbilityContext;
    this.bundle = OfflineBundleStore.loadFromRawfile(ctx);
    if (this.currentOrderIndex < 1) {
      this.currentOrderIndex = 1;
    }
    if (this.earnedCoins < 0) {
      this.earnedCoins = 0;
    }
  }

  aboutToDisappear(): void {
    this.disposeSession();
  }

  private disposeSession(): void {
    if (this.activeHandle > 0) {
      try {
        RustCoreBridge.destroy(this.activeHandle);
      } catch {
        // Ignore teardown error if native handle was already freed.
      }
      this.activeHandle = 0;
    }
  }

  private startLevel(level: OfflineLevelEntry): void {
    if (this.activityCompleted || level.order_index !== this.currentOrderIndex) {
      return;
    }
    this.disposeSession();
    this.rollbackNotice = '';
    this.activeLevel = level;
    try {
      const created = RustCoreBridge.createSession(level.game_id, level.level_json);
      this.activeHandle = created.handle;
      this.updateSnapshotView(created.snapshot);
    } catch (err) {
      this.snapshotSummary = `会话创建失败：${String(err)}`;
    }
  }

  private dispatchNativeAction(action: Record<string, Object>): void {
    if (this.activeHandle <= 0) {
      return;
    }
    try {
      const res = RustCoreBridge.dispatch(this.activeHandle, action);
      this.updateSnapshotView(res.snapshot);
    } catch (err) {
      this.snapshotSummary = `动作执行失败：${String(err)}`;
    }
  }

  private applySettlement(outcome: string, score: number): void {
    if (!this.activeLevel || !this.bundle) {
      return;
    }
    const orderIdx = this.activeLevel.order_index;
    const total = this.bundle.levels.length;
    if (outcome === 'win' || outcome === 'passed') {
      const levelReward = this.activeLevel.reward_config?.soft_currency ?? 35;
      let earned = levelReward;
      if (orderIdx >= total) {
        earned += this.bundle.final_reward_config?.soft_currency ?? 0;
        this.activityCompleted = true;
        this.currentOrderIndex = total + 1;
      } else {
        this.currentOrderIndex = orderIdx + 1;
      }
      this.earnedCoins += earned;
      this.rollbackNotice = '';
      this.snapshotSummary = `第 ${orderIdx} 关通关！得分：${score} · 获得 ${earned} 币`;
    } else {
      // 与在线活动页一致：闯关失败 / 超时 / 放弃均回退 1 关（最低第 1 关）
      const nextIdx = Math.max(1, orderIdx - 1);
      this.activityCompleted = false;
      this.currentOrderIndex = nextIdx;
      this.rollbackNotice = nextIdx < orderIdx
        ? `第 ${orderIdx} 关未通过，已自动回退至第 ${nextIdx} 关`
        : '第 1 关未通过，留在本关重试';
      this.snapshotSummary = `本局未通过（${outcome}）· 得分：${score}`;
    }
  }

  private finalizeActive(forceFail: boolean): void {
    if (this.activeHandle <= 0 || !this.activeLevel) {
      return;
    }
    try {
      const reason = forceFail ? 'abandoned' : 'player_finish';
      const result = RustCoreBridge.finalize(this.activeHandle, reason, forceFail, false);
      const scoreVal = Number(result['score'] ?? 0);
      this.lastScore = Number.isFinite(scoreVal) ? scoreVal : 0;
      const outcome = forceFail ? 'abandoned' : String(result['result'] ?? 'lose');
      this.applySettlement(outcome, this.lastScore);
    } catch (err) {
      this.snapshotSummary = `结算失败：${String(err)}`;
    } finally {
      this.disposeSession();
    }
  }

  private updateSnapshotView(snapshot: Record<string, Object>): void {
    const score = Number(snapshot['score'] ?? 0);
    const status = String(snapshot['status'] ?? 'running');
    this.lastScore = Number.isFinite(score) ? score : 0;
    this.snapshotSummary = `状态：${status} · 当前得分：${this.lastScore}`;
  }

  private levelBadge(orderIndex: number): string {
    if (this.activityCompleted || orderIndex < this.currentOrderIndex) return '已通关';
    if (orderIndex === this.currentOrderIndex) return '当前关卡';
    if (orderIndex === this.currentOrderIndex + 1) return '下一关';
    return '未解锁';
  }

  build() {
    Column({ space: 14 }) {
      // Brand Header
      Row({ space: 12 }) {
        Image($r('app.media.icon'))
          .width(46)
          .height(46)
          .borderRadius(12)
        Column({ space: 4 }) {
          Text('FunGame · 纯鸿蒙原生版')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#fff8e8')
          Text(this.statusText)
            .fontSize(12)
            .fontColor('#d7e6df')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        if (this.bundle) {
          Column({ space: 4 }) {
            Text(this.activityCompleted ? '全部通关' : `第 ${this.currentOrderIndex}/${this.bundle.levels.length} 关`)
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor('#203932')
              .backgroundColor('#fff8e8')
              .borderRadius(14)
              .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            Text(`${this.earnedCoins} 币`)
              .fontSize(11)
              .fontWeight(FontWeight.Medium)
              .fontColor('#ffd68a')
          }
          .alignItems(HorizontalAlign.End)
        }
      }
      .width('100%')
      .padding(14)
      .backgroundColor('#203932')
      .borderRadius(18)

      if (this.rollbackNotice) {
        Text(this.rollbackNotice)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#7c3f00')
          .backgroundColor('#fff6e8')
          .borderRadius(12)
          .padding(10)
          .width('100%')
      }

      // Active Native Session Panel
      if (this.activeLevel) {
        Column({ space: 12 }) {
          Row() {
            Text(`第 ${this.activeLevel.order_index} 关 · ${this.activeLevel.title}`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#24122e')
              .layoutWeight(1)
            Button(this.activeHandle > 0 ? '放弃本关(退1关)' : '返回活动页')
              .fontSize(12)
              .fontColor('#b91c1c')
              .backgroundColor('#fff5f5')
              .height(44)
              .onClick(() => {
                if (this.activeHandle > 0) {
                  this.finalizeActive(true);
                }
                this.activeLevel = null;
              })
          }
          .width('100%')

          Text(this.snapshotSummary || '原生会话运行中...')
            .fontSize(14)
            .fontColor('#8b1448')
            .width('100%')
            .padding(12)
            .backgroundColor('#fff7ef')
            .borderRadius(12)

          Row({ space: 10 }) {
            Button('触发交互')
              .layoutWeight(1)
              .height(44)
              .backgroundColor('#ec4622')
              .fontColor('#ffffff')
              .onClick(() => {
                this.dispatchNativeAction({ type: 'tap', row: 0, col: 0 });
              })
            Button('本地结算')
              .layoutWeight(1)
              .height(44)
              .backgroundColor('#203932')
              .fontColor('#ffffff')
              .onClick(() => {
                this.finalizeActive(false);
              })
          }
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#ffffff')
        .borderRadius(18)
      } else if (this.bundle && this.bundle.levels.length > 0) {
        // Sequential Activity Progression Grid (only current level playable; fail rolls back 1 level)
        Grid() {
          ForEach(this.bundle.levels, (level: OfflineLevelEntry) => {
            GridItem() {
              Column({ space: 8 }) {
                Row() {
                  Text(`第 ${level.order_index} 关`)
                    .fontSize(11)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#203932')
                    .backgroundColor('#edf2ef')
                    .borderRadius(10)
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                  Blank()
                  Text(this.levelBadge(level.order_index))
                    .fontSize(11)
                    .fontColor(level.order_index === this.currentOrderIndex ? '#ec4622' : '#6b5369')
                }
                .width('100%')

                Text(level.title)
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#24122e')
                  .maxLines(2)
                  .width('100%')

                Button(level.order_index === this.currentOrderIndex ? '开始闯关' : this.levelBadge(level.order_index))
                  .width('100%')
                  .height(44)
                  .fontSize(13)
                  .enabled(!this.activityCompleted && level.order_index === this.currentOrderIndex)
                  .fontColor(level.order_index === this.currentOrderIndex ? '#ffffff' : '#6b5369')
                  .backgroundColor(level.order_index === this.currentOrderIndex ? '#ec4622' : '#ece7e2')
                  .borderRadius(10)
                  .onClick(() => {
                    this.startLevel(level);
                  })
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#ffffff')
              .borderRadius(16)
            }
          }, (level: OfflineLevelEntry) => level.level_id)
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .layoutWeight(1)
        .width('100%')
      } else {
        Column({ space: 8 }) {
          Text(`支持原生玩法总数：${this.gameCount}`)
            .fontSize(15)
            .fontColor('#24122e')
          Text('请先执行 scripts/sync-native-assets.mjs 同步离线关卡包与 libfungame_core.so')
            .fontSize(13)
            .fontColor('#6b5369')
        }
        .width('100%')
        .padding(24)
        .backgroundColor('#ffffff')
        .borderRadius(16)
      }
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor('#fffaf3')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
