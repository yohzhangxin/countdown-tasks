/** 日程表：按周浏览日历，选中日期后按四象限展示当天任务（只读） */

import router from '@ohos.router';
import { TaskItem, normalizeQuadrant, focusTotal, formatFocus } from '../data/TaskModel';
import { TimeUtil } from '../utils/TimeUtil';
import { DAY, QUADRANT_LABELS, QUADRANT_SHORT, QUADRANT_COLORS } from '../common/Constants';

@Component
export struct ScheduleView {
  @Prop tasks: TaskItem[] = [];
  @State weekAnchor: number = Date.now();
  @State selectedDay: number = TimeUtil.startOfDay(Date.now());
  @StorageLink('taskCardBackgroundColor') taskCardColor: string = '#FFFFFF';
  private taskImages: Resource[] = [
    $r('app.media.lxh_1'),
    $r('app.media.lxh_2'),
    $r('app.media.lxh_3'),
    $r('app.media.lxh_4'),
    $r('app.media.lxh_5'),
    $r('app.media.lxh_6')
  ];

  private days(): number[] {
    return TimeUtil.weekDays(this.weekAnchor);
  }

  private dayCount(day: number): number {
    let count: number = 0;
    for (let i: number = 0; i < this.tasks.length; i++) {
      if (TimeUtil.sameDay(this.tasks[i].targetTime, day)) {
        count += 1;
      }
    }
    return count;
  }

  private quadrantTasks(day: number, quadrant: number): TaskItem[] {
    const result: TaskItem[] = [];
    for (let i: number = 0; i < this.tasks.length; i++) {
      const task: TaskItem = this.tasks[i];
      if (TimeUtil.sameDay(task.targetTime, day)
        && normalizeQuadrant(task.quadrant) === quadrant) {
        result.push(task);
      }
    }
    result.sort((a: TaskItem, b: TaskItem) => a.targetTime - b.targetTime);
    return result;
  }

  private shiftWeek(delta: number): void {
    this.weekAnchor = this.weekAnchor + delta * 7 * DAY;
    this.selectedDay = this.selectedDay + delta * 7 * DAY;
  }

  private backToToday(): void {
    this.weekAnchor = Date.now();
    this.selectedDay = TimeUtil.startOfDay(Date.now());
  }

  @Builder
  QuadrantBlock(quadrant: number) {
    Column() {
      Row() {
        Text(QUADRANT_SHORT[quadrant])
          .fontSize(10)
          .fontColor('#FFFFFF')
          .backgroundColor(QUADRANT_COLORS[quadrant])
          .borderRadius(4)
          .padding({ left: 5, right: 5, top: 2, bottom: 2 })
        Text(QUADRANT_LABELS[quadrant])
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1D2E')
          .margin({ left: 6 })
        Blank()
        Text(`${this.quadrantTasks(this.selectedDay, quadrant).length} 项`)
          .fontSize(11)
          .fontColor('#8A90A6')
      }
      .width('100%')

      ForEach(this.quadrantTasks(this.selectedDay, quadrant), (task: TaskItem) => {
        Row({ space: 6 }) {
          Text(TimeUtil.timeOf(task.targetTime))
            .fontSize(10)
            .fontColor('#8A90A6')
          Column() {
            Text(task.title)
              .fontSize(12)
              .fontColor('#1A1D2E')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            if (focusTotal(task) > 0) {
              Text(`专注 ${formatFocus(focusTotal(task))}`)
                .fontSize(9)
                .fontColor('#8A90A6')
                .margin({ top: 2 })
            }
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          Image(this.taskImages[task.themeIndex % this.taskImages.length])
            .width(22)
            .height(22)
            .objectFit(ImageFit.Contain)
        }
        .width('100%')
        .padding({ left: 8, right: 6, top: 8, bottom: 8 })
        .backgroundColor(this.taskCardColor)
        .border({ width: 1, color: QUADRANT_COLORS[quadrant] + '66', style: BorderStyle.Solid })
        .borderRadius(10)
        .margin({ top: 6 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/TaskDetail', params: { taskId: task.id } });
        })
      }, (task: TaskItem) => task.id)

      if (this.quadrantTasks(this.selectedDay, quadrant).length === 0) {
        Text('暂无任务')
          .fontSize(11)
          .fontColor('#B7BDCC')
          .margin({ top: 12 })
      }
    }
    .layoutWeight(1)
    .constraintSize({ minHeight: 130 })
    .padding(10)
    .backgroundColor(QUADRANT_COLORS[quadrant] + '12')
    .border({ width: 1, color: QUADRANT_COLORS[quadrant] + '33', style: BorderStyle.Solid })
    .borderRadius(14)
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Column() {
      // 标题
      Row() {
        Column() {
          Text('日程表')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1A1D2E')
          Text('按周查看，任务按四象限归类')
            .fontSize(12)
            .fontColor('#8A90A6')
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('回到本周')
          .fontSize(12)
          .fontColor('#4F6BFF')
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .backgroundColor('#E8EDFF')
          .borderRadius(12)
          .onClick(() => {
            this.backToToday();
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 18, bottom: 6 })

      // 周切换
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
        Text(TimeUtil.weekRange(this.days()))
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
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
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 4, bottom: 8 })

      // 周日历
      Row({ space: 4 }) {
        ForEach(this.days(), (day: number) => {
          Column() {
            Text(TimeUtil.weekLabel(day))
              .fontSize(10)
              .fontColor(TimeUtil.sameDay(day, this.selectedDay) ? '#FFFFFFCC' : '#8A90A6')
            Text(`${new Date(day).getDate()}`)
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor(TimeUtil.sameDay(day, this.selectedDay) ? '#FFFFFF' : '#1A1D2E')
              .margin({ top: 2 })
            Circle()
              .width(5)
              .height(5)
              .fill(this.dayCount(day) > 0
                ? (TimeUtil.sameDay(day, this.selectedDay) ? '#FFFFFF' : '#4F6BFF')
                : '#00000000')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .padding({ top: 8, bottom: 8 })
          .borderRadius(12)
          .backgroundColor(TimeUtil.sameDay(day, this.selectedDay) ? '#4F6BFF' : '#FFFFFF')
          .onClick(() => {
            this.selectedDay = day;
          })
        }, (day: number) => `day_${day}`)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 4, bottom: 10 })

      // 选中日期概览
      Row() {
        Text(`${TimeUtil.formatShortDate(this.selectedDay)} · ${TimeUtil.weekLabel(this.selectedDay)}`)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1A1D2E')
        Blank()
        Text(`当天 ${this.dayCount(this.selectedDay)} 个任务`)
          .fontSize(12)
          .fontColor('#8A90A6')
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 8 })

      // 四象限区
      Scroll() {
        Column() {
          Row({ space: 10 }) {
            this.QuadrantBlock(0)
            this.QuadrantBlock(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)

          Row({ space: 10 }) {
            this.QuadrantBlock(2)
            this.QuadrantBlock(3)
          }
          .width('100%')
          .margin({ top: 10 })
          .alignItems(VerticalAlign.Top)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 2, bottom: 20 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }
}
