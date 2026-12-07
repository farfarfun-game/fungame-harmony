# FunGame 鸿蒙壳（fungame-harmony）

FunGame 的 HarmonyOS NEXT 极简客户端壳（Public 仓库，不含任何游戏核心源码与密钥）。

## 架构定位

- **一期（ArkWeb 壳）**：复用 `fungame-web` / `fungame-game-ui` 前端产物，通过安全同源导航策略加载托管服务地址或内置离线包，并经 JSBridge 接入华为 **Account Kit** 与 **IAP Kit**。
- **二期（可选原生化）**：如需 ArkUI 原生棋盘，底层规则直接复用私有核心库 `@farfarfun/fungame-game-core`（或 Rust 编译的 OHOS N-API `.so`）。

## 安全基线

- 仅允许同源页面与华为授权页在容器内跳转，其余外链交给系统浏览器；
- `file://` / `javascript:` 等危险协议一律拦截（见 `entry/src/main/ets/core/NavigationPolicy.ets`）；
- 签名证书（`.p12` / `.cer` / `.p7b`）严禁入库，见 `TODO-signing.md`。
