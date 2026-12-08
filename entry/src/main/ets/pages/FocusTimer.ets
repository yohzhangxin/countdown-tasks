/** 专注计时：设置倒计时/正计时与时长，执行后把实际专注时长记录到任务 */

import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import {
  TaskItem, FocusRecord, TaskFactory, focusTotal, formatFocus
} from '../data/TaskModel';
import { TaskStore } from '../data/TaskStore';
import { ThemeStore } from '../data/ThemeStore';
import { TimeUtil } from '../utils/TimeUtil';
import { FloatingBall } from '../components/FloatingBall';

function emptyTask(): TaskItem {
  const task: TaskItem = {
    id: '',
    title: '',
    note: '',
    targetTime: Date.now(),
    createdAt: Date.now(),
    themeIndex: 0,
    quadrant: 1,
    focusRecords: [],
    subTasks: []
  };
  return task;
}

@Entry
@Component
struct FocusTimer {
  @State task: TaskItem = emptyTask();
  @State phase: number = 0; // 0 设置 / 1 执行中 / 2 完成
  @State mode: number = 0; // 0 倒计时 / 1 正计时
  @State minutes: number = 25;
  @State customText: string = '';
  @State errorText: string = '';
  @State elapsed: number = 0;
  @StorageLink('appBackgroundColor') bgColor: string = '#F5F7FB';
  @StorageLink('appBackgroundPattern') patternIndex: number = 0;
  private presetMinutes: number[] = [5, 10, 15, 25, 30, 45, 60, 90];
  private taskImages: Resource[] = [
    $r('app.media.lxh_1'),
    $r('app.media.lxh_2'),
    $r('app.media.lxh_3'),
    $r('app.media.lxh_4'),
    $r('app.media.lxh_5'),
    $r('app.media.lxh_6')
  ];
  private store: TaskStore = TaskStore.getInstance();
  private taskId: string = '';
  private durationMs: number = 25 * 60 * 1000;
  private startTs: number = 0;
  private timer: number = 0;
  private patternImages: Resource[] = [
    $r('app.media.pattern_none'),
    $r('app.media.pattern_grid'),
    $r('app.media.pattern_wave'),
    $r('app.media.pattern_square'),
    $r('app.media.pattern_diamond'),
    $r('app.media.pattern_dot'),
    $r('app.media.pattern_slash')
  ];

  async onPageShow(): Promise<void> {
    await this.store.init(getContext(this));
    await ThemeStore.getInstance().init(getContext(this));
    const params: Record<string, string> = router.getParams() as Record<string, string>;
    if (params !== undefined && params['taskId'] !== undefined) {
      this.taskId = params['taskId'];
    }
    if (this.taskId.length > 0) {
      const found: TaskItem | undefined = await this.store.findTask(this.taskId);
      if (found !== undefined) {
        this.task = found;
      }
    }
  }

  aboutToDisappear(): void {
    if (this.timer !== 0) {
      clearInterval(this.timer);
      this.timer = 0;
    }
  }

  onBackPress(): boolean {
    if (this.phase === 1) {
      this.finishFocus();
      return true;
    }
    return false;
  }

  private patternImage(): Resource {
    return this.patternImages[this.patternIndex % this.patternImages.length];
  }

  private currentMinutes(): number {
    const custom: string = this.customText.trim();
    if (custom.length > 0) {
      return parseInt(custom, 10);
    }
    return this.minutes;
  }

  private displayClock(): string {
    if (this.mode === 0) {
      return TimeUtil.clock(this.durationMs - this.elapsed);
    }
    return TimeUtil.clock(this.elapsed);
  }

  private progress(): number {
    if (this.durationMs <= 0) {
      return 0;
    }
    return Math.min(100, Math.floor(this.elapsed * 100 / this.durationMs));
  }

  private startFocus(): void {
    const minutes: number = this.currentMinutes();
    if (isNaN(minutes) || minutes <= 0 || minutes > 600) {
      this.errorText = '请输入 1 到 600 之间的专注分钟数';
      return;
    }
    this.errorText = '';
    this.durationMs = minutes * 60 * 1000;
    this.startTs = Date.now();
    this.elapsed = 0;
    this.phase = 1;
    this.timer = setInterval(() => {
      this.elapsed = Date.now() - this.startTs;
      if (this.mode === 0 && this.elapsed >= this.durationMs) {
        this.elapsed = this.durationMs;
        this.finishFocus();
      }
    }, 200);
  }

  private async finishFocus(): Promise<void> {
    if (this.phase !== 1) {
      return;
    }
    if (this.timer !== 0) {
      clearInterval(this.timer);
      this.timer = 0;
    }
    // 手动结束时按真实结束时刻重新计算，避免定时器刷新间隔造成误差
    const nowElapsed: number = this.startTs > 0 ? Date.now() - this.startTs : this.elapsed;
    let realElapsed: number = Math.max(this.elapsed, nowElapsed);
    if (this.mode === 0 && realElapsed >= this.durationMs) {
      realElapsed = this.durationMs;
    }
    this.elapsed = realElapsed;
    const actual: number = Math.max(1000, Math.round(realElapsed / 1000) * 1000);
    const record: FocusRecord = {
      duration: actual,
      mode: this.mode,
      endTime: Date.now()
    };
    const updated: TaskItem = TaskFactory.cloneWithFocus(this.task, record);
    this.task = updated;
    await this.store.updateTask(updated);
    this.phase = 2;
    promptAction.showToast({ message: '专注时长已记录', duration: 1500 });
  }

  private giveUp(): void {
    if (this.timer !== 0) {
      clearInterval(this.timer);
      this.timer = 0;
    }
    this.elapsed = 0;
    this.phase = 0;
  }

  @Builder
  SetupView() {
    Column() {
      // 关联任务
      Row({ space: 12 }) {
        Image(this.taskImages[this.task.themeIndex % this.taskImages.length])
          .width(46)
          .height(46)
          .objectFit(ImageFit.Contain)
        Column() {
          Text(this.task.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1A1D2E')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(focusTotal(this.task) > 0
            ? `累计专注 ${formatFocus(focusTotal(this.task))}`
            : '还没有专注记录')
            .fontSize(12)
            .fontColor('#8A90A6')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding(14)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)

      // 计时模式
      Text('计时方式')
        .fontSize(13)
        .fontColor('#8A90A6')
        .width('100%')
        .margin({ top: 22, bottom: 10 })
      Row() {
        Text('倒计时')
          .fontSize(14)
          .fontWeight(this.mode === 0 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.mode === 0 ? '#FFFFFF' : '#5A6076')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .padding({ top: 10, bottom: 10 })
          .backgroundColor(this.mode === 0 ? '#4F6BFF' : '#EFF1F6')
          .borderRadius(10)
          .onClick(() => {
            this.mode = 0;
          })
        Text('正计时')
          .fontSize(14)
          .fontWeight(this.mode === 1 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.mode === 1 ? '#FFFFFF' : '#5A6076')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .padding({ top: 10, bottom: 10 })
          .backgroundColor(this.mode === 1 ? '#4F6BFF' : '#EFF1F6')
          .borderRadius(10)
          .margin({ left: 8 })
          .onClick(() => {
            this.mode = 1;
          })
      }
      .width('100%')

      // 专注时长
      Text('专注时长（默认 25 分钟）')
        .fontSize(13)
        .fontColor('#8A90A6')
        .width('100%')
        .margin({ top: 22, bottom: 10 })
      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
        ForEach(this.presetMinutes, (value: number) => {
          Text(`${value} 分钟`)
            .fontSize(13)
            .fontColor(this.customText.length === 0 && this.minutes === value ? '#FFFFFF' : '#4F6BFF')
            .fontWeight(FontWeight.Medium)
            .padding({ left: 14, right: 14, top: 8, bottom: 8 })
            .margin({ right: 8, bottom: 8 })
            .borderRadius(18)
            .backgroundColor(this.customText.length === 0 && this.minutes === value
              ? '#4F6BFF' : '#E8EDFF')
            .onClick(() => {
              this.minutes = value;
              this.customText = '';
              this.errorText = '';
            })
        }, (value: number) => `focus_preset_${value}`)
      }
      .width('100%')

      Row({ space: 10 }) {
        Text('自定义')
          .fontSize(13)
          .fontColor('#8A90A6')
        TextInput({ placeholder: '分钟数' })
          .fontSize(14)
          .height(40)
          .layoutWeight(1)
          .backgroundColor('#FFFFFF')
          .border({ width: 1, color: '#E8EDFF', style: BorderStyle.Solid })
          .borderRadius(10)
          .padding({ left: 12, right: 12 })
          .onChange((value: string) => {
            this.customText = value;
            this.errorText = '';
          })
      }
      .width('100%')
      .margin({ top: 12 })

      if (this.errorText.length > 0) {
        Text(this.errorText)
          .fontSize(12)
          .fontColor('#FF5A5F')
          .width('100%')
          .margin({ top: 10 })
      }

      Text(this.mode === 0
        ? '倒计时到点后自动结束，专注时长精确到秒'
        : '正计时手动结束按实际时刻记录，精确到秒')
        .fontSize(12)
        .fontColor('#8A90A6')
        .width('100%')
        .margin({ top: 16 })
    }
    .width('100%')
  }

  @Builder
  RunningView() {
    Column() {
      Row() {
        Text(this.mode === 0 ? '倒计时专注' : '正计时专注')
          .fontSize(12)
          .fontColor('#4F6BFF')
          .backgroundColor('#E8EDFF')
          .borderRadius(12)
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
        Blank()
        Text(this.task.title)
          .fontSize(13)
          .fontColor('#8A90A6')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
          .textAlign(TextAlign.End)
          .margin({ left: 12 })
      }
      .width('100%')

      Text(this.displayClock())
        .fontSize(52)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1A1D2E')
        .fontFamily('monospace')
        .width('100%')
        .textAlign(TextAlign.Center)
        .margin({ top: 48 })

      Row() {
        Row()
          .width(`${this.progress()}%`)
          .height(8)
          .borderRadius(4)
          .backgroundColor('#4F6BFF')
      }
      .width('100%')
      .height(8)
      .borderRadius(4)
      .backgroundColor('#EFF1F6')
      .margin({ top: 28 })

      Text(this.mode === 0
        ? `目标 ${formatFocus(this.durationMs)} · 到点自动记录`
        : `目标 ${formatFocus(this.durationMs)} · 结束后记录实际时长`)
        .fontSize(12)
        .fontColor('#8A90A6')
        .width('100%')
        .textAlign(TextAlign.Center)
        .margin({ top: 14 })

      Button('结束并记录')
        .fontSize(16)
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Medium)
        .backgroundColor('#4F6BFF')
        .borderRadius(14)
        .height(50)
        .width('100%')
        .margin({ top: 44 })
        .onClick(() => {
          this.finishFocus();
        })

      Button('放弃本次')
        .fontSize(14)
        .fontColor('#8A90A6')
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .height(44)
        .width('100%')
        .margin({ top: 12 })
        .onClick(() => {
          this.giveUp();
        })
    }
    .width('100%')
  }

  @Builder
  ResultView() {
    Column() {
      Stack() {
        Circle()
          .width(96)
          .height(96)
          .fill('#E8F8F1')
        Text('✓')
          .fontSize(48)
          .fontColor('#2BC48A')
          .fontWeight(FontWeight.Bold)
      }
      .width(96)
      .height(96)
      .margin({ top: 70 })

      Text('专注完成')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1A1D2E')
        .margin({ top: 24 })

      Text(`本次专注 ${formatFocus(this.elapsed)}，已计入任务`)
        .fontSize(14)
        .fontColor('#5A6076')
        .margin({ top: 12 })

      Text(`累计专注 ${formatFocus(focusTotal(this.task))}，可在日程表中查看`)
        .fontSize(12)
        .fontColor('#8A90A6')
        .margin({ top: 8 })

      Button('返回任务详情')
        .fontSize(16)
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Medium)
        .backgroundColor('#4F6BFF')
        .borderRadius(14)
        .height(50)
        .width('100%')
        .margin({ top: 48 })
        .onClick(() => {
          router.back();
        })
    }
    .width('100%')
  }

  build() {
    Stack() {
      Column() {
        // 顶部导航
        Row() {
          Row({ space: 6 }) {
            Text('‹')
              .fontSize(30)
              .fontColor('#1A1D2E')
              .width(30)
              .height(30)
              .textAlign(TextAlign.Center)
            Text('返回')
              .fontSize(15)
              .fontColor('#1A1D2E')
          }
          .onClick(() => {
            if (this.phase === 1) {
              this.finishFocus();
            } else {
              router.back();
            }
          })

          Blank()
          Text('专注计时')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1A1D2E')
          Blank()
          Text('   ')
            .fontSize(15)
        }
        .width('100%')
        .padding({ left: 18, right: 20, top: 20, bottom: 8 })

        Scroll() {
          Column() {
            if (this.phase === 0) {
              this.SetupView()
            } else if (this.phase === 1) {
              this.RunningView()
            } else {
              this.ResultView()
            }
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 16, bottom: 32 })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.bgColor)
      .backgroundImage(this.patternImage(), ImageRepeat.XY)
      FloatingBall()
    }
    .width('100%')
    .height('100%')
  }
}
