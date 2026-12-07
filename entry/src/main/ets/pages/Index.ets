import { common } from '@kit.AbilityKit';
import { RustCoreBridge } from '../native/RustCoreBridge';
import { OfflineActivityBundle, OfflineBundleStore, OfflineLevelEntry } from '../core/OfflineBundleStore';

@Entry
@Component
struct Index {
  @State private gameCount: number = 0;
  @State private statusText: string = '正在加载 Rust 原生游戏核心...';
  @State private bundle: OfflineActivityBundle | null = null;
  @State private activeLevel: OfflineLevelEntry | null = null;
  @State private activeHandle: number = 0;
  @State private snapshotSummary: string = '';
  @State private lastScore: number = 0;
  @State private clearedOrderIndexes: number[] = [];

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
    this.disposeSession();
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

  private finalizeActive(): void {
    if (this.activeHandle <= 0 || !this.activeLevel) {
      return;
    }
    try {
      const result = RustCoreBridge.finalize(this.activeHandle, 'player_finish', false, false);
      const scoreVal = Number(result['score'] ?? 0);
      this.lastScore = Number.isFinite(scoreVal) ? scoreVal : 0;
      const outcome = String(result['result'] ?? 'finished');
      if (outcome === 'win' && !this.clearedOrderIndexes.includes(this.activeLevel.order_index)) {
        this.clearedOrderIndexes = [...this.clearedOrderIndexes, this.activeLevel.order_index];
      }
      this.snapshotSummary = `结算完成 · 结果：${outcome} · 得分：${this.lastScore}`;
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
            .fontColor('#24122e')
          Text(this.statusText)
            .fontSize(12)
            .fontColor('#6b5369')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        if (this.bundle) {
          Text(`${this.clearedOrderIndexes.length}/${this.bundle.levels.length}`)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor('#9e2236')
            .backgroundColor('#fff0e4')
            .borderRadius(14)
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
        }
      }
      .width('100%')
      .padding(14)
      .backgroundColor('#ffffff')
      .borderRadius(18)

      // Active Native Session Panel
      if (this.activeLevel) {
        Column({ space: 12 }) {
          Row() {
            Text(`第 ${this.activeLevel.order_index} 关 · ${this.activeLevel.title}`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#24122e')
              .layoutWeight(1)
            Button('返回选关')
              .fontSize(12)
              .fontColor('#24122e')
              .backgroundColor('#f4ede8')
              .height(32)
              .onClick(() => {
                this.disposeSession();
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
              .backgroundColor('#ec4622')
              .fontColor('#ffffff')
              .onClick(() => {
                this.dispatchNativeAction({ type: 'tap', row: 0, col: 0 });
              })
            Button('本地结算')
              .layoutWeight(1)
              .backgroundColor('#220736')
              .fontColor('#ffffff')
              .onClick(() => {
                this.finalizeActive();
              })
          }
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#ffffff')
        .borderRadius(18)
      } else if (this.bundle && this.bundle.levels.length > 0) {
        // 20-Level Offline Showcase Grid
        Grid() {
          ForEach(this.bundle.levels, (level: OfflineLevelEntry) => {
            GridItem() {
              Column({ space: 8 }) {
                Row() {
                  Text(`第 ${level.order_index} 关`)
                    .fontSize(11)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#8b1448')
                    .backgroundColor('#fcecf3')
                    .borderRadius(10)
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                  Blank()
                  if (this.clearedOrderIndexes.includes(level.order_index)) {
                    Text('已通关')
                      .fontSize(11)
                      .fontColor('#0f766e')
                  }
                }
                .width('100%')

                Text(level.title)
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#24122e')
                  .maxLines(2)
                  .width('100%')

                Button('离线开局')
                  .width('100%')
                  .height(34)
                  .fontSize(13)
                  .fontColor('#ffffff')
                  .backgroundColor('#ec4622')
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
