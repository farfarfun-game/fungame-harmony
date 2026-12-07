# fungame-harmony (Public · Pure HarmonyOS NEXT ArkUI + Native `.so` Shell)

FunGame **纯鸿蒙 ArkUI 原生壳**仓库（Public，零玩法规则源码）：

- 通过 OHOS N-API（`entry/src/main/cpp/napi_init.cpp`）直接加载私有核心库 `@farfarfun/fungame-game-core` 编译出的 `libfungame_core.so`（64 位 C-ABI `fg_native_*`）。
- 支持将离线活动包（含 `steam-experience.json` 等完整 20 关活动）打包到 `rawfile/offline/`，纯断网即可在鸿蒙原生界面中运行全部 100 款 Rust 规则内核。
- ArkWeb 版本已独立拆分至 `clients/fungame-harmony-web`。
