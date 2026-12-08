/** 任务与子项的数据模型，以及便于 UI 刷新的不可变构造方法 */

export interface SubTask {
  id: string;
  title: string;
  done: boolean;
}

/** 一次专注记录：实际时长（毫秒）、模式（0 倒计时 / 1 正计时）、结束时间 */
export interface FocusRecord {
  duration: number;
  mode: number;
  endTime: number;
}

export interface TaskItem {
  id: string;
  title: string;
  note: string;
  targetTime: number;
  createdAt: number;
  themeIndex: number;
  quadrant: number;
  focusRecords: FocusRecord[];
  subTasks: SubTask[];
}

/** 兼容旧数据：没有专注记录时返回 0 */
export function focusTotal(task: TaskItem): number {
  const records: FocusRecord[] | undefined = task.focusRecords;
  if (records === undefined || records.length === 0) {
    return 0;
  }
  let total: number = 0;
  for (let i: number = 0; i < records.length; i++) {
    total += records[i].duration;
  }
  return total;
}

/** 把毫秒转为精确到秒的专注时长文案：1小时2分3秒 / 25分12秒 / 45秒 */
export function formatFocus(ms: number): string {
  if (ms <= 0) {
    return '';
  }
  const total: number = Math.floor(ms / 1000);
  const hours: number = Math.floor(total / 3600);
  const minutes: number = Math.floor((total % 3600) / 60);
  const seconds: number = total % 60;
  let text: string = '';
  if (hours > 0) {
    text += `${hours}小时`;
  }
  if (minutes > 0 || hours > 0) {
    text += `${minutes}分`;
  }
  text += `${seconds}秒`;
  return text;
}

/** 兼容旧数据：未设置象限的任务归入「重要不紧急」 */
export function normalizeQuadrant(value: number | undefined): number {
  if (value === undefined || value < 0 || value > 3) {
    return 1;
  }
  return value;
}

export class TaskFactory {
  private static seq: number = 0;

  private static nextId(): string {
    TaskFactory.seq += 1;
    return `${Date.now().toString(36)}_${TaskFactory.seq.toString(36)}`;
  }

  static create(title: string, note: string, targetTime: number, themeIndex: number,
    quadrant: number = 1): TaskItem {
    const task: TaskItem = {
      id: TaskFactory.nextId(),
      title: title,
      note: note,
      targetTime: targetTime,
      createdAt: Date.now(),
      themeIndex: themeIndex,
      quadrant: normalizeQuadrant(quadrant),
      focusRecords: [],
      subTasks: []
    };
    return task;
  }

  static createSubTask(title: string): SubTask {
    const sub: SubTask = {
      id: TaskFactory.nextId(),
      title: title,
      done: false
    };
    return sub;
  }

  /** 用新的子项列表构造任务副本，触发 ArkUI 状态刷新 */
  static cloneWithSubTasks(task: TaskItem, subTasks: SubTask[]): TaskItem {
    const copy: TaskItem = {
      id: task.id,
      title: task.title,
      note: task.note,
      targetTime: task.targetTime,
      createdAt: task.createdAt,
      themeIndex: task.themeIndex,
      quadrant: normalizeQuadrant(task.quadrant),
      focusRecords: TaskFactory.copyFocusRecords(task),
      subTasks: subTasks
    };
    return copy;
  }

  private static copyFocusRecords(task: TaskItem): FocusRecord[] {
    const source: FocusRecord[] | undefined = task.focusRecords;
    const result: FocusRecord[] = [];
    if (source !== undefined) {
      for (let i: number = 0; i < source.length; i++) {
        const record: FocusRecord = source[i];
        result.push({ duration: record.duration, mode: record.mode, endTime: record.endTime });
      }
    }
    return result;
  }

  /** 构造一份完整的任务副本（含子项数组拷贝） */
  static clone(task: TaskItem): TaskItem {
    const subs: SubTask[] = [];
    for (let i = 0; i < task.subTasks.length; i++) {
      const item: SubTask = task.subTasks[i];
      subs.push({ id: item.id, title: item.title, done: item.done });
    }
    return TaskFactory.cloneWithSubTasks(task, subs);
  }

  /** 修改任务的基本信息，返回新对象 */
  static cloneWithInfo(task: TaskItem, title: string, note: string, targetTime: number,
    themeIndex: number, quadrant: number = 1): TaskItem {
    const copy: TaskItem = {
      id: task.id,
      title: title,
      note: note,
      targetTime: targetTime,
      createdAt: task.createdAt,
      themeIndex: themeIndex,
      quadrant: normalizeQuadrant(quadrant),
      focusRecords: TaskFactory.copyFocusRecords(task),
      subTasks: task.subTasks
    };
    return copy;
  }

  /** 追加一条专注记录，返回新任务对象 */
  static cloneWithFocus(task: TaskItem, record: FocusRecord): TaskItem {
    const records: FocusRecord[] = TaskFactory.copyFocusRecords(task);
    records.push(record);
    const copy: TaskItem = {
      id: task.id,
      title: task.title,
      note: task.note,
      targetTime: task.targetTime,
      createdAt: task.createdAt,
      themeIndex: task.themeIndex,
      quadrant: normalizeQuadrant(task.quadrant),
      focusRecords: records,
      subTasks: task.subTasks
    };
    return copy;
  }

  static doneCount(task: TaskItem): number {
    let count: number = 0;
    for (let i = 0; i < task.subTasks.length; i++) {
      if (task.subTasks[i].done) {
        count += 1;
      }
    }
    return count;
  }
}
