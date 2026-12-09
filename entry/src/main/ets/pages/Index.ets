/** 首页：任务列表、倒计时概览、新建任务入口 */

import router from '@ohos.router';
import { TaskItem, TaskFactory } from '../data/TaskModel';
import { TaskStore } from '../data/TaskStore';
import { TimeUtil } from '../utils/TimeUtil';
import { THEME_COLORS, PAGE_DETAIL } from '../common/Constants';
import { AddTaskDialog } from '../components/AddTaskDialog';
import { FloatingBall } from '../components/FloatingBall';
import { ScheduleView } from '../components/ScheduleView';
import { PlanView } from '../components/PlanView';
import { ThemeStore } from '../data/ThemeStore';

@Entry
@Component
struct Index {
  @State tasks: TaskItem[] = [];
  @State now: number = Date.now();
  @State isLoading: boolean = true;
  @State currentTab: number = 0;
  @StorageLink('appBackgroundColor') bgColor: string = '#F5F7FB';
  @StorageLink('appBackgroundPattern') patternIndex: number = 0;
  @StorageLink('taskCardBackgroundColor') taskCardColor: string = '#FFFFFF';
  private store: TaskStore = TaskStore.getInstance();
  private timer: number = 0;
  private taskImages: Resource[] = [
    $r('app.media.lxh_1'),
    $r('app.media.lxh_2'),
    $r('app.media.lxh_3'),
    $r('app.media.lxh_4'),
    $r('app.media.lxh_5'),
    $r('app.media.lxh_6')
  ];
  private patternImages: Resource[] = [
    $r('app.media.pattern_none'),
    $r('app.media.pattern_grid'),
    $r('app.media.pattern_wave'),
    $r('app.media.pattern_square'),
    $r('app.media.pattern_diamond'),
    $r('app.media.pattern_dot'),
    $r('app.media.pattern_slash')
  ];

  private patternImage(): Resource {
    return this.patternImages[this.patternIndex % this.patternImages.length];
  }

  private dialogController: CustomDialogController = new CustomDialogController({
    builder: AddTaskDialog({
      mode: 'add',
      onConfirm: (title: string, note: string, targetTime: number, themeIndex: number,
        quadrant: number) => {
        this.createTask(title, note, targetTime, themeIndex, quadrant);
      }
    }),
    alignment: DialogAlignment.Bottom,
    customStyle: true,
    autoCancel: false
  });

  async aboutToAppear(): Promise<void> {
    this.timer = setInterval(() => {
      this.now = Date.now();
    }, 1000);
  }

  async onPageShow(): Promise<void> {
    await this.store.init(getContext(this));
    await ThemeStore.getInstance().init(getContext(this));
    this.tasks = await this.store.getTasks();
    this.isLoading = false;
  }

  aboutToDisappear(): void {
    if (this.timer !== 0) {
      clearInterval(this.timer);
      this.timer = 0;
    }
  }

  private async createTask(title: string, note: string, targetTime: number,
    themeIndex: number, quadrant: number): Promise<void> {
    const task: TaskItem = TaskFactory.create(title, note, targetTime, themeIndex, quadrant);
    await this.store.addTask(task);
    this.tasks = await this.store.getTasks();
  }

  private sortedTasks(): TaskItem[] {
    const running: TaskItem[] = [];
    const ended: TaskItem[] = [];
    for (let i = 0; i < this.tasks.length; i++) {
      const task: TaskItem = this.tasks[i];
      if (task.targetTime > this.now) {
        running.push(task);
      } else {
        ended.push(task);
      }
    }
    running.sort((a: TaskItem, b: TaskItem) => a.targetTime - b.targetTime);
    ended.sort((a: TaskItem, b: TaskItem) => b.targetTime - a.targetTime);
    return running.concat(ended);
  }

  private runningCount(): number {
    let count: number = 0;
    for (let i = 0; i < this.tasks.length; i++) {
      if (this.tasks[i].targetTime > this.now) {
        count += 1;
      }
    }
    return count;
  }

  private subProgress(task: TaskItem): string {
    return `${TaskFactory.doneCount(task)}/${task.subTasks.length}`;
  }

  private statusText(task: TaskItem): string {
    const remain: number = task.targetTime - this.now;
    if (remain <= 0) {
      return '已结束';
    }
    if (remain < 60 * 60 * 1000) {
      return '即将到达';
    }
    return '进行中';
  }

  private statusColor(task: TaskItem): string {
    const remain: number = task.targetTime - this.now;
    if (remain <= 0) {
      return '#8A90A6';
    }
    if (remain < 60 * 60 * 1000) {
      return '#FF5A5F';
    }
    return '#2BC48A';
  }

  private themeColor(task: TaskItem): string {
    const idx: number = task.themeIndex % THEME_COLORS.length;
    return THEME_COLORS[idx];
  }

  @Builder
  TaskCard(task: TaskItem) {
    Row() {
      Column()
        .width(5)
        .height(112)
        .borderRadius({ topLeft: 3, bottomLeft: 3 })
        .backgroundColor(this.themeColor(task))

      Column() {
        Row() {
          Text(task.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1A1D2E')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
            .margin({ right: 8 })

          Text(this.statusText(task))
            .fontSize(11)
            .fontColor(this.statusColor(task))
            .backgroundColor(this.statusColor(task) + '1A')
            .borderRadius(10)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        }
        .width('100%')

        Text(TimeUtil.formatRemain(task.targetTime - this.now))
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor(task.targetTime > this.now ? '#1A1D2E' : '#B7BDCC')
          .fontFamily('monospace')
          .margin({ top: 8 })
          .alignSelf(ItemAlign.Start)

        Row() {
          Text(`子项 ${this.subProgress(task)}`)
            .fontSize(12)
            .fontColor('#8A90A6')
          Text(' · ')
            .fontSize(12)
            .fontColor('#C7CCD9')
          Text(TimeUtil.formatShortDate(task.targetTime))
            .fontSize(12)
            .fontColor('#8A90A6')
          Blank()
          Text('›')
            .fontSize(22)
            .fontColor('#C7CCD9')
            .margin({ right: 2 })
        }
        .width('100%')
        .margin({ top: 10 })
      }
      .layoutWeight(1)
      .padding({ left: 14, right: 4, top: 14, bottom: 14 })
      .alignItems(HorizontalAlign.Start)

      Image(this.taskImages[task.themeIndex % this.taskImages.length])
        .width(74)
        .height(74)
        .objectFit(ImageFit.Contain)
        .margin({ right: 8 })
    }
    .width('100%')
    .backgroundColor(this.taskCardColor)
    .borderRadius(16)
    .shadow({ radius: 10, color: '#1A1D2E0D', offsetX: 0, offsetY: 4 })
    .onClick(() => {
      router.pushUrl({
        url: PAGE_DETAIL,
        params: { taskId: task.id }
      });
    })
  }

  @Builder
  TabItem(icon: string, label: string, index: number) {
    Column({ space: 2 }) {
      Text(icon)
        .fontSize(20)
        .fontColor(this.currentTab === index ? '#4F6BFF' : '#8A90A6')
      Text(label)
        .fontSize(11)
        .fontColor(this.currentTab === index ? '#4F6BFF' : '#8A90A6')
        .fontWeight(this.currentTab === index ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Stack() {
      Tabs({ barPosition: BarPosition.End }) {
        TabContent() {
          Column() {
            // 顶部标题区
      Column() {
        Row() {
          Column() {
            Text('刻度')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1A1D2E')
            Text('把每一份等待，变成期待')
              .fontSize(12)
              .fontColor('#8A90A6')
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Column() {
            Text(TimeUtil.todayText(this.now))
              .fontSize(12)
              .fontColor('#8A90A6')
          }
          .alignItems(HorizontalAlign.End)
        }
        .width('100%')

        // 统计卡片
        Row({ space: 10 }) {
          Row() {
            Column() {
              Text(`${this.runningCount()}`)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#4F6BFF')
              Text('进行中')
                .fontSize(11)
                .fontColor('#8A90A6')
                .margin({ top: 2 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .height(74)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)
          .padding({ left: 16, right: 12 })
          .layoutWeight(1)

          Row() {
            Column() {
              Text(`${this.tasks.length - this.runningCount()}`)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2BC48A')
              Text('已结束')
                .fontSize(11)
                .fontColor('#8A90A6')
                .margin({ top: 2 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .height(74)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)
          .padding({ left: 16, right: 12 })
          .layoutWeight(1)

          Row() {
            Column() {
              Text(`${this.tasks.length}`)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#A855F7')
              Text('全部任务')
                .fontSize(11)
                .fontColor('#8A90A6')
                .margin({ top: 2 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .height(74)
          .backgroundColor('#FFFFFF')
          .borderRadius(14)
          .padding({ left: 16, right: 12 })
          .layoutWeight(1)
        }
        .width('100%')
        .margin({ top: 20 })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 26, bottom: 8 })

      // 任务列表 / 空状态
      if (this.tasks.length > 0) {
        List({ space: 12 }) {
          ForEach(this.sortedTasks(), (task: TaskItem) => {
            ListItem() {
              this.TaskCard(task)
            }
          }, (task: TaskItem) => task.id)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 20, right: 20, top: 8, bottom: 12 })
        .scrollBar(BarState.Off)
      } else {
        Column() {
          Stack() {
            Circle()
              .width(110)
              .height(110)
              .fill('#E8EDFF')
            Circle()
              .width(78)
              .height(78)
              .fill('#FFFFFF')
            Text('◷')
              .fontSize(46)
              .fontColor('#4F6BFF')
          }
          .width(110)
          .height(110)

          Text('还没有倒计时任务')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1A1D2E')
            .margin({ top: 24 })
          Text('点击下方按钮，为期待的事情创建一个倒计时')
            .fontSize(13)
            .fontColor('#8A90A6')
            .margin({ top: 8 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }

      // 新建任务按钮
      Row() {
        Button() {
          Row({ space: 8 }) {
            Text('＋')
              .fontSize(22)
              .fontColor('#FFFFFF')
              .margin({ top: -2 })
            Text('新建倒计时任务')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
          }
        }
        .width('100%')
        .height(52)
        .borderRadius(16)
        .backgroundColor('#4F6BFF')
        .shadow({ radius: 14, color: '#4F6BFF40', offsetX: 0, offsetY: 6 })
        .onClick(() => {
          this.dialogController.open();
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 8, bottom: 28 })
          }
          .width('100%')
          .height('100%')
        }
        .tabBar(this.TabItem('◷', '倒计时', 0))

        TabContent() {
          ScheduleView({ tasks: this.tasks })
        }
        .tabBar(this.TabItem('▦', '日程表', 1))

        TabContent() {
          PlanView({ tasks: this.tasks })
        }
        .tabBar(this.TabItem('◫', '视图', 2))
      }
      .width('100%')
      .height('100%')
      .barHeight(56)
      .barBackgroundColor('#FFFFFF')
      .backgroundColor(this.bgColor)
      .backgroundImage(this.patternImage(), ImageRepeat.XY)
      .onChange((index: number) => {
        this.currentTab = index;
      })
      FloatingBall()
    }
    .width('100%')
    .height('100%')
  }
}
