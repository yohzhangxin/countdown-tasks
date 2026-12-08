/** 任务详情：实时倒计时、子项管理、进度统计、编辑与删除 */

import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import {
  TaskItem, SubTask, TaskFactory, normalizeQuadrant, focusTotal, formatFocus
} from '../data/TaskModel';
import { TaskStore } from '../data/TaskStore';
import { TimeUtil } from '../utils/TimeUtil';
import { THEME_COLORS, PAGE_FOCUS } from '../common/Constants';
import { AddTaskDialog } from '../components/AddTaskDialog';
import { FloatingBall } from '../components/FloatingBall';
import { ThemeStore } from '../data/ThemeStore';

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
struct TaskDetail {
  @State task: TaskItem = emptyTask();
  @State now: number = Date.now();
  @State newSubTitle: string = '';
  @State isLoading: boolean = true;
  @StorageLink('appBackgroundColor') bgColor: string = '#F5F7FB';
  @StorageLink('appBackgroundPattern') patternIndex: number = 0;
  private taskId: string = '';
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
  private editDialog: CustomDialogController | undefined = undefined;

  aboutToAppear(): void {
    const params: Record<string, string> = router.getParams() as Record<string, string>;
    if (params !== undefined && params['taskId'] !== undefined) {
      this.taskId = params['taskId'];
    }
    this.timer = setInterval(() => {
      this.now = Date.now();
    }, 1000);
  }

  async onPageShow(): Promise<void> {
    await this.store.init(getContext(this));
    await ThemeStore.getInstance().init(getContext(this));
    if (this.taskId.length > 0) {
      const found: TaskItem | undefined = await this.store.findTask(this.taskId);
      if (found !== undefined) {
        this.task = found;
        this.isLoading = false;
      }
    }
  }

  aboutToDisappear(): void {
    if (this.timer !== 0) {
      clearInterval(this.timer);
      this.timer = 0;
    }
  }

  private themeColor(): string {
    return THEME_COLORS[this.task.themeIndex % THEME_COLORS.length];
  }

  private patternImage(): Resource {
    return this.patternImages[this.patternIndex % this.patternImages.length];
  }

  private gradientColors(): [string, number][] {
    const colors: [string, number][] = [
      [this.themeColor(), 0],
      ['#7C5CFF', 1]
    ];
    return colors;
  }

  private remain(): number {
    return this.task.targetTime - this.now;
  }

  private doneCount(): number {
    return TaskFactory.doneCount(this.task);
  }

  private progressPercent(): number {
    if (this.task.subTasks.length === 0) {
      return 0;
    }
    return Math.floor(this.doneCount() * 100 / this.task.subTasks.length);
  }

  private buildSubTasks(items: SubTask[]): SubTask[] {
    const result: SubTask[] = [];
    for (let i = 0; i < items.length; i++) {
      const item: SubTask = items[i];
      result.push({ id: item.id, title: item.title, done: item.done });
    }
    return result;
  }

  private async commitSubTasks(items: SubTask[]): Promise<void> {
    const updated: TaskItem = TaskFactory.cloneWithSubTasks(this.task, items);
    this.task = updated;
    await this.store.updateTask(updated);
  }

  private async toggleSub(index: number): Promise<void> {
    const items: SubTask[] = this.buildSubTasks(this.task.subTasks);
    const target: SubTask = items[index];
    items[index] = { id: target.id, title: target.title, done: !target.done };
    await this.commitSubTasks(items);
  }

  private async addSub(): Promise<void> {
    const title: string = this.newSubTitle.trim();
    if (title.length === 0) {
      promptAction.showToast({ message: '请输入子项内容', duration: 1500 });
      return;
    }
    if (title.length > 60) {
      promptAction.showToast({ message: '子项最多 60 个字', duration: 1500 });
      return;
    }
    const items: SubTask[] = this.buildSubTasks(this.task.subTasks);
    items.push(TaskFactory.createSubTask(title));
    this.newSubTitle = '';
    await this.commitSubTasks(items);
  }

  private async deleteSub(index: number): Promise<void> {
    const items: SubTask[] = [];
    for (let i = 0; i < this.task.subTasks.length; i++) {
      if (i !== index) {
        const item: SubTask = this.task.subTasks[i];
        items.push({ id: item.id, title: item.title, done: item.done });
      }
    }
    await this.commitSubTasks(items);
  }

  private openEdit(): void {
    this.editDialog = new CustomDialogController({
      builder: AddTaskDialog({
        mode: 'edit',
        initialTitle: this.task.title,
        initialNote: this.task.note,
        initialTargetTime: this.task.targetTime,
        initialTheme: this.task.themeIndex,
        initialQuadrant: normalizeQuadrant(this.task.quadrant),
        onConfirm: (title: string, note: string, targetTime: number, themeIndex: number,
          quadrant: number) => {
          this.saveEdit(title, note, targetTime, themeIndex, quadrant);
        }
      }),
      alignment: DialogAlignment.Bottom,
      customStyle: true,
      autoCancel: false
    });
    if (this.editDialog !== undefined) {
      this.editDialog.open();
    }
  }

  private async saveEdit(title: string, note: string, targetTime: number,
    themeIndex: number, quadrant: number): Promise<void> {
    const updated: TaskItem = TaskFactory.cloneWithInfo(this.task, title, note, targetTime,
      themeIndex, quadrant);
    this.task = updated;
    await this.store.updateTask(updated);
    promptAction.showToast({ message: '任务已更新', duration: 1500 });
  }

  private confirmDelete(): void {
    AlertDialog.show({
      title: '删除任务',
      message: `确定删除「${this.task.title}」吗？其下所有子项将一并删除。`,
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#FF5A5F',
        action: () => {
          this.store.deleteTask(this.task.id).then(() => {
            router.back();
          });
        }
      },
      cancelable: true
    });
  }

  @Builder
  TimeBlock(value: number, unit: string) {
    Column() {
      Text(value < 10 ? `0${value}` : `${value}`)
        .fontSize(30)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .fontFamily('monospace')
      Text(unit)
        .fontSize(11)
        .fontColor('#FFFFFFCC')
        .margin({ top: 2 })
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .backgroundColor('#FFFFFF2B')
    .borderRadius(12)
  }

  @Builder
  CountdownCard() {
    Stack() {
      Column() {
        Row() {
        Text(this.remain() > 0 ? '倒计时进行中' : '倒计时已结束')
          .fontSize(12)
          .fontColor('#FFFFFFE6')
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor('#FFFFFF33')
          .borderRadius(12)
        Blank()
        Text(TimeUtil.describe(this.remain()))
          .fontSize(12)
          .fontColor('#FFFFFFE6')
      }
      .width('100%')

      Text(this.task.title)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .width('100%')
        .margin({ top: 16 })
        .maxLines(2)

      if (this.task.note.length > 0) {
        Text(this.task.note)
          .fontSize(13)
          .fontColor('#FFFFFFCC')
          .width('100%')
          .margin({ top: 6 })
          .maxLines(2)
      }

      Row({ space: 6 }) {
        this.TimeBlock(TimeUtil.splitRemain(this.remain())[0], '天')
        Text(':').fontSize(18).fontColor('#FFFFFF99')
        this.TimeBlock(TimeUtil.splitRemain(this.remain())[1], '时')
        Text(':').fontSize(18).fontColor('#FFFFFF99')
        this.TimeBlock(TimeUtil.splitRemain(this.remain())[2], '分')
        Text(':').fontSize(18).fontColor('#FFFFFF99')
        this.TimeBlock(TimeUtil.splitRemain(this.remain())[3], '秒')
      }
      .width('100%')
      .margin({ top: 22 })

      Row() {
        Text('目标时间')
          .fontSize(12)
          .fontColor('#FFFFFFCC')
        Blank()
        Text(TimeUtil.formatDate(this.task.targetTime))
          .fontSize(12)
          .fontColor('#FFFFFF')
      }
      .width('100%')
      .margin({ top: 16 })
    }
      .width('100%')
      .padding(20)
      .borderRadius(20)
      .linearGradient({
        angle: 135,
        colors: this.gradientColors()
      })
      .shadow({ radius: 18, color: '#4F6BFF33', offsetX: 0, offsetY: 8 })

      Image(this.taskImages[this.task.themeIndex % this.taskImages.length])
        .width(170)
        .height(170)
        .objectFit(ImageFit.Contain)
        .opacity(0.3)
        .position({ right: -18, top: 6 })
    }
    .width('100%')
    .clip(true)
  }

  @Builder
  ProgressCard() {
    Column() {
      Row() {
        Text('子项进度')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1A1D2E')
        Blank()
        Text(`${this.doneCount()} / ${this.task.subTasks.length}`)
          .fontSize(14)
          .fontColor(this.themeColor())
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')

      Row() {
        Row()
          .width(`${this.progressPercent()}%`)
          .height(8)
          .borderRadius(4)
          .backgroundColor(this.themeColor())
      }
      .width('100%')
      .height(8)
      .borderRadius(4)
      .backgroundColor('#EFF1F6')
      .margin({ top: 12 })

      Text(this.task.subTasks.length === 0
        ? '还没有子项，添加一个把任务拆解开吧'
        : (this.progressPercent() === 100 ? '全部子项已完成，做得漂亮！' : `已完成 ${this.progressPercent()}%`))
        .fontSize(12)
        .fontColor('#8A90A6')
        .width('100%')
        .margin({ top: 10 })
    }
    .width('100%')
    .padding(18)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .margin({ top: 16 })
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
          router.back();
        })

        Blank()

        Text('任务详情')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1A1D2E')

        Blank()

        Text('编辑')
          .fontSize(15)
          .fontColor('#4F6BFF')
          .padding({ left: 12, right: 4, top: 8, bottom: 8 })
          .onClick(() => {
            this.openEdit();
          })
      }
      .width('100%')
      .padding({ left: 18, right: 20, top: 20, bottom: 8 })

      Scroll() {
        Column() {
          this.CountdownCard()
          this.ProgressCard()

          // 专注计时入口
          Row({ space: 12 }) {
            Text('◷')
              .fontSize(24)
              .fontColor('#4F6BFF')
              .width(30)
              .textAlign(TextAlign.Center)
            Column() {
              Text('专注计时')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor('#1A1D2E')
              Text(focusTotal(this.task) > 0
                ? `累计专注 ${formatFocus(focusTotal(this.task))} · 点击查看记录`
                : '开始一段不受打扰的专注时间')
                .fontSize(12)
                .fontColor('#8A90A6')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            Text('›')
              .fontSize(22)
              .fontColor('#C7CCD9')
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 16 })
          .onClick(() => {
            router.pushUrl({
              url: PAGE_FOCUS,
              params: { taskId: this.task.id }
            });
          })

          // 子项列表
          Column() {
            Row() {
              Text('任务子项')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor('#1A1D2E')
              Blank()
              Text(`${this.task.subTasks.length} 项`)
                .fontSize(12)
                .fontColor('#8A90A6')
            }
            .width('100%')
            .margin({ bottom: 10 })

            if (this.task.subTasks.length > 0) {
              ForEach(this.task.subTasks, (sub: SubTask, index: number) => {
                Row({ space: 12 }) {
                  Stack() {
                    Circle()
                      .width(24)
                      .height(24)
                      .fill(sub.done ? this.themeColor() : '#FFFFFF')
                      .stroke({ width: 1.5, color: sub.done ? this.themeColor() : '#C7CCD9' })
                    if (sub.done) {
                      Text('✓')
                        .fontSize(14)
                        .fontColor('#FFFFFF')
                        .fontWeight(FontWeight.Bold)
                    }
                  }
                  .width(24)
                  .height(24)
                  .onClick(() => {
                    this.toggleSub(index);
                  })

                  Text(sub.title)
                    .fontSize(14)
                    .fontColor(sub.done ? '#B7BDCC' : '#1A1D2E')
                    .decoration({ type: sub.done ? TextDecorationType.LineThrough : TextDecorationType.None })
                    .layoutWeight(1)
                    .maxLines(2)
                    .onClick(() => {
                      this.toggleSub(index);
                    })

                  Text('×')
                    .fontSize(20)
                    .fontColor('#C7CCD9')
                    .width(24)
                    .height(24)
                    .textAlign(TextAlign.Center)
                    .onClick(() => {
                      this.deleteSub(index);
                    })
                }
                .width('100%')
                .padding({ left: 14, right: 12, top: 12, bottom: 12 })
                .backgroundColor('#FFFFFF')
                .borderRadius(12)
                .margin({ bottom: 8 })
              }, (sub: SubTask, index: number) => sub.id)
            } else {
              Column() {
                Text('还没有子项')
                  .fontSize(13)
                  .fontColor('#8A90A6')
                Text('在下方输入框添加第一个子项')
                  .fontSize(12)
                  .fontColor('#B7BDCC')
                  .margin({ top: 4 })
              }
              .width('100%')
              .padding({ top: 26, bottom: 26 })
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
            }

            // 添加子项
            Row({ space: 8 }) {
              TextInput({ placeholder: '添加一个子项，例如：准备资料' })
                .fontSize(14)
                .fontColor('#1A1D2E')
                .placeholderColor('#B7BDCC')
                .backgroundColor('#FFFFFF')
                .border({ width: 1, color: '#E8EDFF', style: BorderStyle.Solid })
                .borderRadius(12)
                .height(44)
                .layoutWeight(1)
                .padding({ left: 12, right: 12 })
                .onChange((value: string) => {
                  this.newSubTitle = value;
                })
                .onSubmit(() => {
                  this.addSub();
                })

              Button('添加')
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor(this.themeColor())
                .borderRadius(12)
                .height(44)
                .padding({ left: 18, right: 18 })
                .onClick(() => {
                  this.addSub();
                })
            }
            .width('100%')
            .margin({ top: 8 })
          }
          .width('100%')
          .margin({ top: 20 })

          // 删除任务
          Text('删除这个任务')
            .fontSize(14)
            .fontColor('#FF5A5F')
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding({ top: 18, bottom: 18, left: 12, right: 12 })
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .margin({ top: 24 })
            .onClick(() => {
              this.confirmDelete();
            })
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
