/** 基于 @ohos.data.preferences 的本地持久化存储 */

import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { TaskItem } from './TaskModel';
import { STORAGE_KEY } from '../common/Constants';

const PREF_NAME: string = 'countdown_tasks_preferences';

export class TaskStore {
  private static instance: TaskStore = new TaskStore();
  private pref: preferences.Preferences | undefined = undefined;

  static getInstance(): TaskStore {
    return TaskStore.instance;
  }

  async init(context: common.Context): Promise<void> {
    try {
      this.pref = await preferences.getPreferences(context, PREF_NAME);
    } catch (error) {
      console.error(`[TaskStore] init failed: ${String(error)}`);
    }
  }

  async getTasks(): Promise<TaskItem[]> {
    if (this.pref === undefined) {
      return [];
    }
    try {
      const raw: string = (await this.pref.get(STORAGE_KEY, '[]')) as string;
      const list: TaskItem[] = JSON.parse(raw) as TaskItem[];
      return list;
    } catch (error) {
      console.error(`[TaskStore] load failed: ${String(error)}`);
      return [];
    }
  }

  async saveTasks(tasks: TaskItem[]): Promise<void> {
    if (this.pref === undefined) {
      return;
    }
    try {
      await this.pref.put(STORAGE_KEY, JSON.stringify(tasks));
      await this.pref.flush();
    } catch (error) {
      console.error(`[TaskStore] save failed: ${String(error)}`);
    }
  }

  async addTask(task: TaskItem): Promise<void> {
    const tasks: TaskItem[] = await this.getTasks();
    tasks.unshift(task);
    await this.saveTasks(tasks);
  }

  async updateTask(task: TaskItem): Promise<void> {
    const tasks: TaskItem[] = await this.getTasks();
    for (let i = 0; i < tasks.length; i++) {
      if (tasks[i].id === task.id) {
        tasks[i] = task;
        break;
      }
    }
    await this.saveTasks(tasks);
  }

  async deleteTask(id: string): Promise<void> {
    const tasks: TaskItem[] = await this.getTasks();
    const next: TaskItem[] = [];
    for (let i = 0; i < tasks.length; i++) {
      if (tasks[i].id !== id) {
        next.push(tasks[i]);
      }
    }
    await this.saveTasks(next);
  }

  async findTask(id: string): Promise<TaskItem | undefined> {
    const tasks: TaskItem[] = await this.getTasks();
    for (let i = 0; i < tasks.length; i++) {
      if (tasks[i].id === id) {
        return tasks[i];
      }
    }
    return undefined;
  }
}
