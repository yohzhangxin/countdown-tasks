/** 计划视图：月 / 周 / 日三种粒度展示任务，四象限使用全局统一配色填充背景 */

import router from '@ohos.router';
import { TaskItem, normalizeQuadrant, focusTotal, formatFocus } from '../data/TaskModel';
import { TimeUtil } from '../utils/TimeUtil';
import {
  DAY,
  QUADRANT_LABELS,
  QUADRANT_SHORT,
  QUADRANT_COLORS,
  QUADRANT_HINTS
} from '../common/Constants';

@Component
export struct PlanView {
  @Prop tasks: TaskItem[] = [];
  @State viewMode: number = 0;
  @State monthAnchor: number = Date.now();
  @State weekAnchor: number = Date.now();
  @State selectedDay: number = TimeUtil.startOfDay(Date.now());
  @StorageLink('taskCardBackgroundColor') taskCardColor: string = '#FFFFFF';

  private weekNames: string[] = ['一', '二', '三', '四', '五', '六', '日'];
  private viewNames: string[] = ['月视图', '周视图', '日视图'];
  private taskImages: Resource[] = [
    $r('app.media.lxh_1'),
    $r('app.media.lxh_2'),
    $r('app.media.lxh_3'),
    $r('app.media.lxh_4'),
    $r('app.media.lxh_5'),
    $r('app.media.lxh_6')
  ];

  private dayTasks(day: number): TaskItem[] {
    const result: TaskItem[] = [];
    for (let i: number = 0; i < this.tasks.length; i++) {
      if (TimeUtil.sameDay(this.tasks[i].targetTime, day)) {
        result.push(this.tasks[i]);
      }
    }
    result.sort((a: TaskItem, b: TaskItem) => a.targetTime - b.targetTime);
    return result;
  }

  private monthRows(): number[][] {
    const days: number[] = TimeUtil.monthDays(this.monthAnchor);
    const rows: number[][] = [];
    for (let i: number = 0; i < days.length; i += 7) {
      const row: number[] = [];
      for (let j: number = 0; j < 7; j++) {
        row.push(days[i + j]);
      }
      rows.push(row);
    }
    return rows;
  }

  private weekDays(): number[] {
    return TimeUtil.weekDays(this.weekAnchor);
  }

  private inCurrentMonth(day: number): boolean {
    const a: Date = new Date(this.monthAnchor);
    const d: Date = new Date(day);
    return a.getFullYear() === d.getFullYear() && a.getMonth() === d.getMonth();
  }

  private shiftMonth(delta: number): void {
    this.monthAnchor = TimeUtil.shiftMonth(this.monthAnchor, delta);
    this.selectedDay = TimeUtil.shiftMonthDay(this.selectedDay, delta);
  }

  private shiftWeek(delta: number): void {
    this.weekAnchor = this.weekAnchor + delta * 7 * DAY;
    this.selectedDay = this.selectedDay + delta * 7 * DAY;
  }

  private shiftDay(delta: number): void {
    this.selectedDay = this.selectedDay + delta * DAY;
    this.weekAnchor = this.selectedDay;
    this.monthAnchor = this.selectedDay;
  }

  private backToday(): void {
    const today: number = TimeUtil.startOfDay(Date.now());
    this.selectedDay = today;
    this.weekAnchor = today;
    this.monthAnchor = today;
  }

  private quadrantColor(quadrant: number): string {
    return QUADRANT_COLORS[quadrant];
  }

  @Builder
  ViewSwitch() {
    Row({ space: 4 }) {
      ForEach(this.viewNames, (name: string, index: number) => {
        Text(name)
          .fontSize(13)
          .fontWeight(this.viewMode === index ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.viewMode === index ? '#FFFFFF' : '#4F6BFF')
          .backgroundColor(this.viewMode === index ? '#4F6BFF' : '#E8EDFF')
          .borderRadius(10)
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.viewMode = index;
          })
      }, (name: string) => name)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 10, bottom: 6 })
  }

  @Builder
  MonthNav() {
    Row({ space: 12 }) {
      Text('‹')
        .fontSize(24)
        .fontColor('#4F6BFF')
        .width(28)
        .height(28)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.shiftMonth(-1);
        })
      Text(TimeUtil.monthLabel(this.monthAnchor))
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1A1D2E')
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Text('›')
        .fontSize(24)
        .fontColor('#4F6BFF')
        .width(28)
        .height(28)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.shiftMonth(1);
        })
      Text('今天')
        .fontSize(12)
        .fontColor('#4F6BFF')
        .backgroundColor('#E8EDFF')
        .borderRadius(12)
        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
        .onClick(() => {
          this.backToday();
        })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 6, bottom: 8 })
  }

  @Builder
  WeekNav() {
    Row({ space: 12 }) {
      Text('‹')
        .fontSize(24)
        .fontColor('#4F6BFF')
        .width(28)
        .height(28)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.shiftWeek(-1);
        })
      Text(TimeUtil.weekRange(this.weekDays()))
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1A1D2E')
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Text('›')
        .fontSize(24)
        .fontColor('#4F6BFF')
        .width(28)
        .height(28)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.shiftWeek(1);
        })
      Text('今天')
        .fontSize(12)
        .fontColor('#4F6BFF')
        .backgroundColor('#E8EDFF')
        .borderRadius(12)
        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
        .onClick(() => {
          this.backToday();
        })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 6, bottom: 8 })
  }

  @Builder
  TaskChip(task: TaskItem) {
    Text(task.title)
      .fontSize(8)
      .fontColor('#FFFFFF')
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .width('100%')
      .textAlign(TextAlign.Center)
      .backgroundColor(this.quadrantColor(normalizeQuadrant(task.quadrant)))
      .borderRadius(4)
      .padding({ left: 2, right: 2, top: 2, bottom: 2 })
      .margin({ top: 2 })
  }

  @Builder
  MonthCell(day: number) {
    Column({ space: 1 }) {
      Text(`${new Date(day).getDate()}`)
        .fontSize(13)
        .fontWeight(TimeUtil.sameDay(day, Date.now()) ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(TimeUtil.sameDay(day, this.selectedDay) ? '#FFFFFF'
          : (this.inCurrentMonth(day) ? '#1A1D2E' : '#B7BDCC'))
      ForEach(this.dayTasks(day).slice(0, 2), (task: TaskItem) => {
        this.TaskChip(task)
      }, (task: TaskItem) => task.id)
      if (this.dayTasks(day).length > 2) {
        Text(`+${this.dayTasks(day).length - 2}`)
          .fontSize(8)
          .fontColor(TimeUtil.sameDay(day, this.selectedDay) ? '#FFFFFFCC' : '#8A90A6')
      }
    }
    .width('100%')
    .height(64)
    .padding({ top: 5, bottom: 3, left: 2, right: 2 })
    .borderRadius(8)
    .opacity(this.inCurrentMonth(day) ? 1 : 0.55)
    .backgroundColor(TimeUtil.sameDay(day, this.selectedDay) ? '#4F6BFF' : '#FFFFFF')
    .onClick(() => {
      this.selectedDay = day;
      this.monthAnchor = day;
    })
  }

  @Builder
  WeekCell(day: number) {
    Column() {
      Text(TimeUtil.weekLabel(day))
        .fontSize(10)
        .fontColor(TimeUtil.sameDay(day, this.selectedDay) ? '#FFFFFFCC' : '#8A90A6')
      Text(`${new Date(day).getDate()}`)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(TimeUtil.sameDay(day, this.selectedDay) ? '#FFFFFF' : '#1A1D2E')
        .margin({ top: 2 })
      Column() {
        ForEach(this.dayTasks(day).slice(0, 4), (task: TaskItem) => {
          this.TaskChip(task)
        }, (task: TaskItem) => task.id)
        if (this.dayTasks(day).length > 4) {
          Text(`+${this.dayTasks(day).length - 4}`)
            .fontSize(9)
            .fontColor('#8A90A6')
            .margin({ top: 3 })
        }
      }
      .width('100%')
      .margin({ top: 6 })
    }
    .layoutWeight(1)
    .padding({ top: 8, bottom: 8, left: 3, right: 3 })
    .borderRadius(10)
    .backgroundColor(TimeUtil.sameDay(day, this.selectedDay) ? '#4F6BFF' : '#FFFFFF')
    .onClick(() => {
      this.selectedDay = day;
    })
  }

  @Builder
  WeekdayHeader() {
    Row({ space: 3 }) {
      ForEach(this.weekNames, (name: string) => {
        Text(name)
          .fontSize(11)
          .fontColor('#8A90A6')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
      }, (name: string) => name)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 2, bottom: 6 })
  }

  @Builder
  QuadrantSection(day: number, quadrant: number) {
    Column() {
      Row() {
        Text(QUADRANT_SHORT[quadrant])
          .fontSize(10)
          .fontColor('#FFFFFF')
          .backgroundColor(this.quadrantColor(quadrant))
          .borderRadius(4)
          .padding({ left: 5, right: 5, top: 2, bottom: 2 })
        Text(QUADRANT_LABELS[quadrant])
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1D2E')
          .margin({ left: 6 })
        Text(QUADRANT_HINTS[quadrant])
          .fontSize(10)
          .fontColor(this.quadrantColor(quadrant))
          .margin({ left: 6 })
        Blank()
        Text(`${this.dayTasks(day).filter((task: TaskItem) => normalizeQuadrant(task.quadrant) === quadrant).length} 项`)
          .fontSize(11)
          .fontColor('#8A90A6')
      }
      .width('100%')

      ForEach(this.dayTasks(day).filter((task: TaskItem) => normalizeQuadrant(task.quadrant) === quadrant),
        (task: TaskItem) => {
          Row({ space: 8 }) {
            Column()
              .width(4)
              .height(42)
              .borderRadius(2)
              .backgroundColor(this.quadrantColor(quadrant))
            Text(TimeUtil.timeOf(task.targetTime))
              .fontSize(11)
              .fontColor('#8A90A6')
            Column() {
              Text(task.title)
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor('#1A1D2E')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              if (focusTotal(task) > 0) {
                Text(`专注 ${formatFocus(focusTotal(task))}`)
                  .fontSize(10)
                  .fontColor('#8A90A6')
                  .margin({ top: 2 })
              }
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            Image(this.taskImages[task.themeIndex % this.taskImages.length])
              .width(24)
              .height(24)
              .objectFit(ImageFit.Contain)
          }
          .width('100%')
          .padding({ left: 8, right: 8, top: 8, bottom: 8 })
          .backgroundColor(this.taskCardColor)
          .border({ width: 1, color: this.quadrantColor(quadrant) + '55', style: BorderStyle.Solid })
          .borderRadius(10)
          .margin({ top: 6 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/TaskDetail', params: { taskId: task.id } });
          })
        }, (task: TaskItem) => task.id)

      if (this.dayTasks(day).filter((task: TaskItem) => normalizeQuadrant(task.quadrant) === quadrant).length === 0) {
        Text('暂无任务')
          .fontSize(11)
          .fontColor('#B7BDCC')
          .margin({ top: 10 })
          .width('100%')
          .textAlign(TextAlign.Center)
      }
    }
    .width('100%')
    .padding(10)
    .backgroundColor(this.quadrantColor(quadrant) + '14')
    .border({ width: 1, color: this.quadrantColor(quadrant) + '33', style: BorderStyle.Solid })
    .borderRadius(14)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  DayPlan(day: number) {
    Column() {
      Row() {
        Column() {
          Text(`${TimeUtil.formatShortDate(day)} · 周${TimeUtil.weekLabel(day)}`)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1A1D2E')
          Text('按四象限查看当日计划')
            .fontSize(11)
            .fontColor('#8A90A6')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text(`共 ${this.dayTasks(day).length} 项`)
          .fontSize(12)
          .fontColor('#4F6BFF')
          .backgroundColor('#E8EDFF')
          .borderRadius(12)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 8, bottom: 8 })

      Column({ space: 10 }) {
        this.QuadrantSection(day, 0)
        this.QuadrantSection(day, 1)
        this.QuadrantSection(day, 2)
        this.QuadrantSection(day, 3)
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 20 })
    }
    .width('100%')
  }

  @Builder
  MonthView() {
    Column() {
      this.MonthNav()
      this.WeekdayHeader()
      Column({ space: 3 }) {
        ForEach(this.monthRows(), (row: number[]) => {
          Row({ space: 3 }) {
            ForEach(row, (day: number) => {
              this.MonthCell(day)
            }, (day: number) => `month_day_${day}`)
          }
          .width('100%')
        }, (row: number[]) => `month_row_${row[0]}`)
      }
      .width('100%')
      .padding({ left: 12, right: 12 })
      Scroll() {
        this.DayPlan(this.selectedDay)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  WeekView() {
    Column() {
      this.WeekNav()
      Row({ space: 4 }) {
        ForEach(this.weekDays(), (day: number) => {
          this.WeekCell(day)
        }, (day: number) => `week_day_${day}`)
      }
      .width('100%')
      .height(154)
      .padding({ left: 14, right: 14, bottom: 8 })
      Scroll() {
        this.DayPlan(this.selectedDay)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  DayNav() {
    Row({ space: 12 }) {
      Text('‹')
        .fontSize(26)
        .fontColor('#4F6BFF')
        .width(32)
        .height(32)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.shiftDay(-1);
        })
      Column() {
        Text(`${TimeUtil.formatShortDate(this.selectedDay)} · 周${TimeUtil.weekLabel(this.selectedDay)}`)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1D2E')
        if (TimeUtil.sameDay(this.selectedDay, Date.now())) {
          Text('今天')
            .fontSize(10)
            .fontColor('#4F6BFF')
            .margin({ top: 2 })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
      Text('›')
        .fontSize(26)
        .fontColor('#4F6BFF')
        .width(32)
        .height(32)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          this.shiftDay(1);
        })
      Text('今天')
        .fontSize(12)
        .fontColor('#4F6BFF')
        .backgroundColor('#E8EDFF')
        .borderRadius(12)
        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
        .onClick(() => {
          this.backToday();
        })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 8, bottom: 10 })
  }

  @Builder
  DayView() {
    Column() {
      this.DayNav()
      Scroll() {
        this.DayPlan(this.selectedDay)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Column() {
      Row() {
        Column() {
          Text('计划')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1A1D2E')
          Text('月 / 周 / 日，任务按四象限着色')
            .fontSize(12)
            .fontColor('#8A90A6')
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 18, bottom: 2 })

      this.ViewSwitch()

      if (this.viewMode === 0) {
        this.MonthView()
      } else if (this.viewMode === 1) {
        this.WeekView()
      } else {
        this.DayView()
      }
    }
    .width('100%')
    .height('100%')
  }
}
