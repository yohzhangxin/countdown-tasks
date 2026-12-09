/** 倒计时与时间格式化工具 */

export class TimeUtil {
  static pad2(value: number): string {
    return value < 10 ? `0${value}` : `${value}`;
  }

  /** 拆分为 [天, 时, 分, 秒] */
  static splitRemain(ms: number): number[] {
    const total: number = Math.max(0, Math.floor(ms / 1000));
    return [
      Math.floor(total / 86400),
      Math.floor((total % 86400) / 3600),
      Math.floor((total % 3600) / 60),
      total % 60
    ];
  }

  /** 紧凑格式：1天 02:30:15 / 02:30:15 */
  static formatRemain(ms: number): string {
    if (ms <= 0) {
      return '00:00:00';
    }
    const parts: number[] = TimeUtil.splitRemain(ms);
    const hms: string = `${TimeUtil.pad2(parts[1])}:${TimeUtil.pad2(parts[2])}:${TimeUtil.pad2(parts[3])}`;
    return parts[0] > 0 ? `${parts[0]}天 ${hms}` : hms;
  }

  /** 完整日期时间：2026-12-25 09:30 */
  static formatDate(ts: number): string {
    const d: Date = new Date(ts);
    return `${d.getFullYear()}-${TimeUtil.pad2(d.getMonth() + 1)}-${TimeUtil.pad2(d.getDate())} ` +
      `${TimeUtil.pad2(d.getHours())}:${TimeUtil.pad2(d.getMinutes())}`;
  }

  /** 短日期：12月25日 */
  static formatShortDate(ts: number): string {
    const d: Date = new Date(ts);
    return `${TimeUtil.pad2(d.getMonth() + 1)}月${TimeUtil.pad2(d.getDate())}日`;
  }

  /** 相对描述：距今 3 天 / 已结束 */
  static describe(ms: number): string {
    if (ms <= 0) {
      return '已结束';
    }
    const parts: number[] = TimeUtil.splitRemain(ms);
    if (parts[0] > 0) {
      return `还剩 ${parts[0]} 天`;
    }
    if (parts[1] > 0) {
      return `还剩 ${parts[1]} 小时`;
    }
    if (parts[2] > 0) {
      return `还剩 ${parts[2]} 分钟`;
    }
    return `还剩 ${parts[3]} 秒`;
  }

  /** 今天的中文日期与星期 */
  static todayText(now: number): string {
    const d: Date = new Date(now);
    const weekdays: string[] = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六'];
    return `${d.getMonth() + 1}月${d.getDate()}日 · ${weekdays[d.getDay()]}`;
  }

  /** 当天 00:00 的时间戳 */
  static startOfDay(ts: number): number {
    const d: Date = new Date(ts);
    d.setHours(0, 0, 0, 0);
    return d.getTime();
  }

  /** 两个时间戳是否属于同一天（本地时区） */
  static sameDay(a: number, b: number): boolean {
    const da: Date = new Date(a);
    const db: Date = new Date(b);
    return da.getFullYear() === db.getFullYear()
      && da.getMonth() === db.getMonth()
      && da.getDate() === db.getDate();
  }

  /** 以周一为一周起点，返回该周 7 天 00:00 的时间戳 */
  static weekDays(anchor: number): number[] {
    const d: Date = new Date(anchor);
    d.setHours(0, 0, 0, 0);
    const offset: number = (d.getDay() + 6) % 7;
    d.setDate(d.getDate() - offset);
    const days: number[] = [];
    for (let i: number = 0; i < 7; i++) {
      days.push(d.getTime());
      d.setDate(d.getDate() + 1);
    }
    return days;
  }

  /** 一天对应的短周标签：一 / 二 / … / 日 */
  static weekLabel(ts: number): string {
    const labels: string[] = ['日', '一', '二', '三', '四', '五', '六'];
    return labels[new Date(ts).getDay()];
  }

  /** 以周一为首日，返回当月所在 6 周共 42 天的 00:00 时间戳 */
  static monthDays(anchor: number): number[] {
    const d: Date = new Date(anchor);
    d.setDate(1);
    d.setHours(0, 0, 0, 0);
    d.setDate(1 - ((d.getDay() + 6) % 7));
    const days: number[] = [];
    for (let i: number = 0; i < 42; i++) {
      days.push(d.getTime());
      d.setDate(d.getDate() + 1);
    }
    return days;
  }

  /** 月份加减，返回目标月 1 号 00:00 的时间戳 */
  static shiftMonth(anchor: number, delta: number): number {
    const d: Date = new Date(anchor);
    d.setDate(1);
    d.setHours(0, 0, 0, 0);
    d.setMonth(d.getMonth() + delta);
    return d.getTime();
  }

  /** 月份加减并尽量保留原来的「几号」，例如 1月31日 → 2月28日 */
  static shiftMonthDay(anchor: number, delta: number): number {
    const d: Date = new Date(anchor);
    const day: number = d.getDate();
    d.setDate(1);
    d.setHours(0, 0, 0, 0);
    d.setMonth(d.getMonth() + delta);
    const lastDay: number = new Date(d.getFullYear(), d.getMonth() + 1, 0).getDate();
    d.setDate(Math.min(day, lastDay));
    return d.getTime();
  }

  /** 月份标题：2026年12月 */
  static monthLabel(ts: number): string {
    const d: Date = new Date(ts);
    return `${d.getFullYear()}年${d.getMonth() + 1}月`;
  }

  /** 一周范围：12月7日 - 12月13日 */
  static weekRange(days: number[]): string {
    if (days.length === 0) {
      return '';
    }
    const first: Date = new Date(days[0]);
    const last: Date = new Date(days[days.length - 1]);
    return `${first.getMonth() + 1}月${first.getDate()}日 - ${last.getMonth() + 1}月${last.getDate()}日`;
  }

  /** 时刻：09:30 */
  static timeOf(ts: number): string {
    const d: Date = new Date(ts);
    return `${TimeUtil.pad2(d.getHours())}:${TimeUtil.pad2(d.getMinutes())}`;
  }

  /** 专注计时显示：00:25:00（小时可超过 24） */
  static clock(ms: number): string {
    const total: number = Math.max(0, Math.floor(ms / 1000));
    const hours: number = Math.floor(total / 3600);
    const minutes: number = Math.floor((total % 3600) / 60);
    const seconds: number = total % 60;
    return `${TimeUtil.pad2(hours)}:${TimeUtil.pad2(minutes)}:${TimeUtil.pad2(seconds)}`;
  }
}
