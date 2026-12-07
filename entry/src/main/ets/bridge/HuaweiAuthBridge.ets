/**
 * JSBridge contract exposed to ArkWeb (`window.fungameHarmony`) for HarmonyOS
 * Account Kit login and IAP Kit activity unlock verification against `fungame-api`.
 */
export interface HuaweiBridgeContract {
  readonly isHarmonyRuntime: boolean;
  getHuaweiAuthCode(): Promise<string | null>;
  queryOwnedProducts(): Promise<string[]>;
  purchaseActivityProduct(productId: string): Promise<boolean>;
}
