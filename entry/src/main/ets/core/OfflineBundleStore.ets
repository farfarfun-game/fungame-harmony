import { common } from '@kit.AbilityKit';
import { util } from '@kit.ArkTS';

export interface OfflineLevelEntry {
  order_index: number;
  level_id: string;
  game_id: number;
  title: string;
  level_json: Record<string, Object>;
}

export interface OfflineActivityBundle {
  schema_version: number;
  bundle_id: string;
  activity_id: string;
  activity_code: string;
  name: string;
  name_en: string;
  description: string;
  levels: OfflineLevelEntry[];
}

export class OfflineBundleStore {
  static loadFromRawfile(context: common.UIAbilityContext): OfflineActivityBundle | null {
    try {
      const bytes: Uint8Array = context.resourceManager.getRawFileContentSync('offline/steam-experience.json');
      const decoder = util.TextDecoder.create('utf-8');
      const jsonText = decoder.decodeToString(bytes);
      return JSON.parse(jsonText) as OfflineActivityBundle;
    } catch {
      return null;
    }
  }
}
