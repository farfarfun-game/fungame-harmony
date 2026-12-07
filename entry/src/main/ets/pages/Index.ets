import { RustCoreBridge } from '../native/RustCoreBridge';

@Entry
@Component
struct Index {
  @State private gameCount: number = 0;
  @State private statusText: string = '正在加载 Rust 原生游戏核心...';

  aboutToAppear(): void {
    try {
      const ids = RustCoreBridge.supportedGameIds();
      this.gameCount = ids.length;
      this.statusText = `Rust 原生内核就绪 · 已装载 ${ids.length} 款离线玩法`;
    } catch (err) {
      this.statusText = `内核初始化失败: ${String(err)}`;
    }
  }

  build() {
    Column({ space: 16 }) {
      Text('FunGame · 纯鸿蒙原生版')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
      Text(this.statusText)
        .fontSize(15)
        .fontColor('#555555')
      Text(`支持游戏总数：${this.gameCount}`)
        .fontSize(14)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(24)
  }
}
