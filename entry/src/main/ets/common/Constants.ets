/** 全局常量与快捷时长选项 */

export interface QuickOption {
  label: string;
  duration: number;
}

export const MINUTE: number = 60 * 1000;
export const HOUR: number = 60 * MINUTE;
export const DAY: number = 24 * HOUR;

export const QUICK_OPTIONS: QuickOption[] = [
  { label: '15分钟', duration: 15 * MINUTE },
  { label: '1小时', duration: HOUR },
  { label: '1天', duration: DAY },
  { label: '3天', duration: 3 * DAY },
  { label: '7天', duration: 7 * DAY },
  { label: '30天', duration: 30 * DAY }
];

export const THEME_COLORS: string[] = [
  '#4F6BFF',
  '#FF7A59',
  '#2BC48A',
  '#A855F7',
  '#EC4899',
  '#0EA5E9'
];

export const PAGE_INDEX: string = 'pages/Index';
export const PAGE_DETAIL: string = 'pages/TaskDetail';
export const PAGE_FOCUS: string = 'pages/FocusTimer';

export const STORAGE_KEY: string = 'task_list_storage';

/** 四象限：重要紧急 / 重要不紧急 / 紧急不重要 / 不重要不紧急 */
export const QUADRANT_LABELS: string[] = [
  '重要紧急',
  '重要不紧急',
  '紧急不重要',
  '不重要不紧急'
];
export const QUADRANT_SHORT: string[] = ['Q1', 'Q2', 'Q3', 'Q4'];
export const QUADRANT_COLORS: string[] = [
  '#FF5A5F',
  '#4F6BFF',
  '#F59E0B',
  '#8A90A6'
];
export const QUADRANT_HINTS: string[] = [
  '立即处理',
  '计划安排',
  '委托处理',
  '尽量减少'
];
