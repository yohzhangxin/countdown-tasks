/** 新建 / 编辑任务弹窗：支持快捷时长与自定义日期时间 */

import {
  QuickOption, QUICK_OPTIONS, THEME_COLORS, DAY,
  QUADRANT_LABELS, QUADRANT_SHORT, QUADRANT_COLORS
} from '../common/Constants';

@CustomDialog
export struct AddTaskDialog {
  controller: CustomDialogController;
  mode: string = 'add';
  initialTitle: string = '';
  initialNote: string = '';
  initialTargetTime: number = 0;
  initialTheme: number = 0;
  initialQuadrant: number = 1;
  onConfirm: (title: string, note: string, targetTime: number, themeIndex: number,
    quadrant: number) => void = () => {};

  @State titleText: string = '';
  @State noteText: string = '';
  @State themeIndex: number = 0;
  @State quadrantIndex: number = 1;
  @State quickIndex: number = 2;
  @State useCustom: boolean = false;
  @State pickedDate: Date = new Date(Date.now() + DAY);
  @State datePickerSeed: Date = new Date(Date.now() + DAY);
  @State pickedHour: number = 9;
  @State pickedMinute: number = 0;
  @State errorText: string = '';
  private themeImages: Resource[] = [
    $r('app.media.lxh_1'),
    $r('app.media.lxh_2'),
    $r('app.media.lxh_3'),
    $r('app.media.lxh_4'),
    $r('app.media.lxh_5'),
    $r('app.media.lxh_6')
  ];
  private themeNames: string[] = ['仰望星空', '甜甜入睡', '快乐喝奶', '玩毛线球', '雨中撑伞', '抱鱼大笑'];

  aboutToAppear(): void {
    this.titleText = this.initialTitle;
    this.noteText = this.initialNote;
    this.themeIndex = this.initialTheme;
    this.quadrantIndex = this.initialQuadrant;
    if (this.mode === 'edit' && this.initialTargetTime > 0) {
      this.useCustom = true;
      const d: Date = new Date(this.initialTargetTime);
      this.pickedDate = d;
      this.datePickerSeed = d;
      this.pickedHour = d.getHours();
      this.pickedMinute = d.getMinutes();
    } else {
      this.datePickerSeed = this.pickedDate;
    }
  }

  private confirm(): void {
    if (this.titleText.trim().length === 0) {
      this.errorText = '请输入任务名称';
      return;
    }
    let target: number = 0;
    if (this.useCustom) {
      target = new Date(
        this.pickedDate.getFullYear(),
        this.pickedDate.getMonth(),
        this.pickedDate.getDate(),
        this.pickedHour,
        this.pickedMinute,
        0
      ).getTime();
      if (target <= Date.now()) {
        this.errorText = '目标时间需要晚于当前时间';
        return;
      }
    } else {
      target = Date.now() + QUICK_OPTIONS[this.quickIndex].duration;
    }
    this.onConfirm(this.titleText.trim(), this.noteText.trim(), target,
      this.themeIndex, this.quadrantIndex);
    this.controller.close();
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Column() {
          Text(this.mode === 'edit' ? '编辑任务' : '新建倒计时任务')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1A1D2E')
          Text(this.mode === 'edit' ? '修改任务信息与目标时间' : '为这件事设定一个期待的时刻')
            .fontSize(12)
            .fontColor('#8A90A6')
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('×')
          .fontSize(28)
          .fontColor('#8A90A6')
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.controller.close();
          })
      }
      .width('100%')
      .padding({ left: 20, right: 8, top: 20, bottom: 12 })

      Scroll() {
        Column() {
          // 任务名称
          Text('任务名称')
            .fontSize(13)
            .fontColor('#8A90A6')
            .width('100%')
            .margin({ bottom: 8 })
          TextInput({ placeholder: '例如：产品发布会 / 考试倒计时' })
            .fontSize(16)
            .fontColor('#1A1D2E')
            .placeholderColor('#B7BDCC')
            .backgroundColor('#F5F7FB')
            .borderRadius(12)
            .height(48)
            .width('100%')
            .padding({ left: 14, right: 14 })
            .onChange((value: string) => {
              this.titleText = value;
              this.errorText = '';
            })

          // 备注
          Text('备注（可选）')
            .fontSize(13)
            .fontColor('#8A90A6')
            .width('100%')
            .margin({ top: 18, bottom: 8 })
          TextInput({ placeholder: '写下你想记住的细节' })
            .fontSize(15)
            .fontColor('#1A1D2E')
            .placeholderColor('#B7BDCC')
            .backgroundColor('#F5F7FB')
            .borderRadius(12)
            .height(44)
            .width('100%')
            .padding({ left: 14, right: 14 })
            .onChange((value: string) => {
              this.noteText = value;
            })

          // 四象限分类
          Text('任务分类（四象限）')
            .fontSize(13)
            .fontColor('#8A90A6')
            .width('100%')
            .margin({ top: 18, bottom: 8 })
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
            ForEach(QUADRANT_LABELS, (label: string, index: number) => {
              Column() {
                Text(`${QUADRANT_SHORT[index]} · ${label}`)
                  .fontSize(12)
                  .fontWeight(this.quadrantIndex === index ? FontWeight.Bold : FontWeight.Normal)
                  .fontColor(this.quadrantIndex === index ? QUADRANT_COLORS[index] : '#5A6076')
                Text(index === 0 ? '立即处理' : (index === 1 ? '计划安排' : (index === 2 ? '委托处理' : '尽量减少')))
                  .fontSize(10)
                  .fontColor('#8A90A6')
                  .margin({ top: 3 })
              }
              .width('47%')
              .padding({ top: 9, bottom: 9, left: 10, right: 6 })
              .margin({ right: 6, bottom: 8 })
              .backgroundColor(this.quadrantIndex === index ? '#F0F3FF' : '#F5F7FB')
              .border({
                width: this.quadrantIndex === index ? 1.5 : 0,
                color: QUADRANT_COLORS[index],
                style: BorderStyle.Solid
              })
              .borderRadius(10)
              .alignItems(HorizontalAlign.Start)
              .onClick(() => {
                this.quadrantIndex = index;
              })
            }, (label: string, index: number) => `quadrant_${index}`)
          }
          .width('100%')

          // 主题色
          Text('主题色')
            .fontSize(13)
            .fontColor('#8A90A6')
            .width('100%')
            .margin({ top: 18, bottom: 10 })
          Row({ space: 14 }) {
            ForEach(THEME_COLORS, (color: string, index: number) => {
              Stack() {
                Circle()
                  .width(30)
                  .height(30)
                  .fill(color)
                if (this.themeIndex === index) {
                  Text('✓')
                    .fontSize(16)
                    .fontColor('#FFFFFF')
                    .fontWeight(FontWeight.Bold)
                }
              }
              .width(34)
              .height(34)
              .border({
                width: this.themeIndex === index ? 2 : 0,
                color: '#1A1D2E',
                style: BorderStyle.Solid
              })
              .borderRadius(17)
              .onClick(() => {
                this.themeIndex = index;
              })
            }, (color: string, index: number) => `theme_${index}`)
          }
          .width('100%')

          Row({ space: 12 }) {
            Image(this.themeImages[this.themeIndex])
              .width(62)
              .height(62)
              .objectFit(ImageFit.Contain)
            Column() {
              Text('主题形象')
                .fontSize(13)
                .fontColor('#1A1D2E')
                .fontWeight(FontWeight.Medium)
              Text(this.themeNames[this.themeIndex])
                .fontSize(12)
                .fontColor('#8A90A6')
                .margin({ top: 3 })
            }
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding({ left: 6, top: 8 })

          // 时间设定方式
          Text('倒计时设定')
            .fontSize(13)
            .fontColor('#8A90A6')
            .width('100%')
            .margin({ top: 20, bottom: 10 })

          Row() {
            Text('快捷时长')
              .fontSize(14)
              .fontColor(this.useCustom ? '#8A90A6' : '#4F6BFF')
              .fontWeight(this.useCustom ? FontWeight.Normal : FontWeight.Medium)
            Blank()
            Toggle({ type: ToggleType.Switch, isOn: this.useCustom })
              .selectedColor('#4F6BFF')
              .width(46)
              .height(26)
              .onChange((isOn: boolean) => {
                this.useCustom = isOn;
                this.errorText = '';
              })
            Text('指定日期')
              .fontSize(14)
              .fontColor(this.useCustom ? '#4F6BFF' : '#8A90A6')
              .margin({ left: 8 })
          }
          .width('100%')
          .padding({ left: 12, right: 12, top: 10, bottom: 10 })
          .backgroundColor('#F5F7FB')
          .borderRadius(12)

          if (!this.useCustom) {
            Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
              ForEach(QUICK_OPTIONS, (option: QuickOption, index: number) => {
                Text(option.label)
                  .fontSize(13)
                  .fontColor(this.quickIndex === index ? '#FFFFFF' : '#4F6BFF')
                  .fontWeight(FontWeight.Medium)
                  .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                  .margin({ right: 8, bottom: 8 })
                  .borderRadius(18)
                  .backgroundColor(this.quickIndex === index ? '#4F6BFF' : '#E8EDFF')
                  .onClick(() => {
                    this.quickIndex = index;
                  })
              }, (option: QuickOption, index: number) => `quick_${index}`)
            }
            .width('100%')
            .margin({ top: 12 })
          } else {
            Column() {
              DatePicker({
                start: new Date('2024-01-01'),
                end: new Date('2035-12-31'),
                selected: this.datePickerSeed
              })
                .height(150)
                .onChange((value: DatePickerResult) => {
                  if (value.year !== undefined && value.month !== undefined && value.day !== undefined) {
                    this.pickedDate = new Date(value.year, value.month - 1, value.day,
                      this.pickedHour, this.pickedMinute, 0);
                  }
                })

              TimePicker({ selected: new Date(2024, 0, 1, 9, 0) })
                .height(150)
                .useMilitaryTime(true)
                .onChange((value: TimePickerResult) => {
                  if (value.hour !== undefined && value.minute !== undefined) {
                    this.pickedHour = value.hour;
                    this.pickedMinute = value.minute;
                  }
                })
            }
            .width('100%')
            .margin({ top: 8 })
          }

          if (this.errorText.length > 0) {
            Text(this.errorText)
              .fontSize(12)
              .fontColor('#FF5A5F')
              .width('100%')
              .margin({ top: 10 })
          }
        }
        .width('100%')
        .padding({ bottom: 8 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      // 底部按钮
      Row({ space: 12 }) {
        Button('取消')
          .fontSize(15)
          .fontColor('#5A6076')
          .backgroundColor('#EFF1F6')
          .borderRadius(12)
          .height(46)
          .layoutWeight(1)
          .onClick(() => {
            this.controller.close();
          })
        Button(this.mode === 'edit' ? '保存修改' : '创建任务')
          .fontSize(15)
          .fontColor('#FFFFFF')
          .backgroundColor('#4F6BFF')
          .borderRadius(12)
          .height(46)
          .layoutWeight(2)
          .onClick(() => {
            this.confirm();
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 24 })
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius({ topLeft: 24, topRight: 24 })
    .padding({ bottom: 0 })
  }
}
