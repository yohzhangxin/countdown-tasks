/** 应用背景色存储：AppStorage 负责跨页面实时同步，preferences 负责持久化 */

import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

const PREF_NAME: string = 'countdown_theme_preferences';
const KEY_BG: string = 'background_color';
const KEY_PATTERN: string = 'background_pattern';
const KEY_TASK_CARD_BG: string = 'task_card_background';

export const BG_STORAGE_KEY: string = 'appBackgroundColor';
export const PATTERN_STORAGE_KEY: string = 'appBackgroundPattern';
export const TASK_CARD_STORAGE_KEY: string = 'taskCardBackgroundColor';
export const DEFAULT_BG: string = '#F5F7FB';
export const DEFAULT_TASK_CARD_BG: string = '#FFFFFF';
export const PATTERN_NAMES: string[] = ['无图案', '网格', '波浪', '方块', '菱形', '圆点', '斜线'];

export const BG_COLORS: string[] = [
  '#F5F7FB',
  '#FFFFFF',
  '#FDF8E7',
  '#EAF7EE',
  '#E9F3FF',
  '#F3EDFF',
  '#FFF0F3',
  '#EDF1F7'
];

/** 任务卡片底色：比软件背景略柔和，保证深色文字可读 */
export const TASK_CARD_COLORS: string[] = [
  '#FFFFFF',
  '#FDF8E7',
  '#EAF7EE',
  '#E9F3FF',
  '#F3EDFF',
  '#FFF0F3',
  '#EDF1F7',
  '#FFF6E8'
];

export class ThemeStore {
  private static instance: ThemeStore = new ThemeStore();
  private pref: preferences.Preferences | undefined = undefined;

  static getInstance(): ThemeStore {
    return ThemeStore.instance;
  }

  async init(context: common.Context): Promise<string> {
    try {
      this.pref = await preferences.getPreferences(context, PREF_NAME);
      const raw: string = (await this.pref.get(KEY_BG, DEFAULT_BG)) as string;
      const pattern: number = (await this.pref.get(KEY_PATTERN, 0)) as number;
      const card: string = (await this.pref.get(KEY_TASK_CARD_BG, DEFAULT_TASK_CARD_BG)) as string;
      AppStorage.SetOrCreate(BG_STORAGE_KEY, raw);
      AppStorage.SetOrCreate(PATTERN_STORAGE_KEY, pattern);
      AppStorage.SetOrCreate(TASK_CARD_STORAGE_KEY, card);
      return raw;
    } catch (error) {
      AppStorage.SetOrCreate(BG_STORAGE_KEY, DEFAULT_BG);
      AppStorage.SetOrCreate(PATTERN_STORAGE_KEY, 0);
      AppStorage.SetOrCreate(TASK_CARD_STORAGE_KEY, DEFAULT_TASK_CARD_BG);
      return DEFAULT_BG;
    }
  }

  async setColor(color: string): Promise<void> {
    AppStorage.SetOrCreate(BG_STORAGE_KEY, color);
    if (this.pref !== undefined) {
      try {
        await this.pref.put(KEY_BG, color);
        await this.pref.flush();
      } catch (error) {
        console.error(`[ThemeStore] save failed: ${String(error)}`);
      }
    }
  }

  async setPattern(index: number): Promise<void> {
    AppStorage.SetOrCreate(PATTERN_STORAGE_KEY, index);
    if (this.pref !== undefined) {
      try {
        await this.pref.put(KEY_PATTERN, index);
        await this.pref.flush();
      } catch (error) {
        console.error(`[ThemeStore] save pattern failed: ${String(error)}`);
      }
    }
  }

  async setTaskCardColor(color: string): Promise<void> {
    AppStorage.SetOrCreate(TASK_CARD_STORAGE_KEY, color);
    if (this.pref !== undefined) {
      try {
        await this.pref.put(KEY_TASK_CARD_BG, color);
        await this.pref.flush();
      } catch (error) {
        console.error(`[ThemeStore] save task card color failed: ${String(error)}`);
      }
    }
  }
}
