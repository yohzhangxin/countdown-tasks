/** 可拖动悬浮框：默认半隐藏在屏幕边缘，点击展开背景色调色菜单 */

import display from '@ohos.display';
import {
  BG_COLORS, DEFAULT_BG, DEFAULT_TASK_CARD_BG, TASK_CARD_COLORS, PATTERN_NAMES, ThemeStore
} from '../data/ThemeStore';

const BALL_SIZE: number = 56;
const HALF: number = 28;

@Component
export struct FloatingBall {
  @StorageLink('appBackgroundColor') bgColor: string = DEFAULT_BG;
  @StorageLink('appBackgroundPattern') patternIndex: number = 0;
  @StorageLink('taskCardBackgroundColor') taskCardColor: string = DEFAULT_TASK_CARD_BG;
  @State x: number = 0;
  @State y: number = 0;
  @State menuOpen: boolean = false;
  @State screenW: number = 360;
  @State screenH: number = 780;
  private startX: number = 0;
  private startY: number = 0;
  private moved: boolean = false;
  private patternImages: Resource[] = [
    $r('app.media.pattern_none'),
    $r('app.media.pattern_grid'),
    $r('app.media.pattern_wave'),
    $r('app.media.pattern_square'),
    $r('app.media.pattern_diamond'),
    $r('app.media.pattern_dot'),
    $r('app.media.pattern_slash')
  ];

  aboutToAppear(): void {
    try {
      const d: display.Display = display.getDefaultDisplaySync();
      this.screenW = px2vp(d.width);
      this.screenH = px2vp(d.height);
    } catch (error) {
      this.screenW = 360;
      this.screenH = 780;
    }
    this.x = this.screenW - HALF;
    this.y = this.screenH * 0.55;
  }

  private snap(): void {
    if (this.x > this.screenW / 2) {
      this.x = this.screenW - HALF;
    } else {
      this.x = -HALF;
    }
    this.y = Math.max(60, Math.min(this.y, this.screenH - 140));
  }

  private menuX(): number {
    if (this.x > this.screenW / 2) {
      return this.screenW - 236;
    }
    return 16;
  }

  private menuY(): number {
    return Math.max(16, Math.min(this.y - 30, this.screenH - 490));
  }

  private async pickColor(color: string): Promise<void> {
    await ThemeStore.getInstance().setColor(color);
  }

  private async pickPattern(index: number): Promise<void> {
    await ThemeStore.getInstance().setPattern(index);
  }

  private async pickTaskCardColor(color: string): Promise<void> {
    await ThemeStore.getInstance().setTaskCardColor(color);
  }

  @Builder
  ColorDot(color: string) {
    Stack() {
      Circle()
        .width(34)
        .height(34)
        .fill(color)
      if (this.bgColor === color) {
        Circle()
          .width(39)
          .height(39)
          .fill('#00000000')
          .stroke({ width: 2, color: '#4F6BFF' })
      }
    }
    .width(40)
    .height(40)
    .onClick(() => {
      this.pickColor(color);
    })
  }

  @Builder
  TaskCardColorDot(color: string) {
    Stack() {
      Circle()
        .width(34)
        .height(34)
        .fill(color)
        .stroke({ width: 1, color: '#E8EDFF' })
      if (this.taskCardColor === color) {
        Circle()
          .width(39)
          .height(39)
          .fill('#00000000')
          .stroke({ width: 2, color: '#4F6BFF' })
      }
    }
    .width(40)
    .height(40)
    .onClick(() => {
      this.pickTaskCardColor(color);
    })
  }

  @Builder
  PatternTile(index: number) {
    Stack() {
      Column()
        .width(36)
        .height(36)
        .backgroundColor('#FFFFFF')
        .backgroundImage(this.patternImages[index], ImageRepeat.XY)
        .border({ width: 1, color: '#E8EDFF', style: BorderStyle.Solid })
        .borderRadius(8)
      if (this.patternIndex === index) {
        Column()
          .width(40)
          .height(40)
          .border({ width: 2, color: '#4F6BFF', style: BorderStyle.Solid })
          .borderRadius(10)
      }
    }
    .width(40)
    .height(40)
    .onClick(() => {
      this.pickPattern(index);
    })
  }

  build() {
    Stack() {
      // 悬浮球
      Column() {
        Row({ space: 4 }) {
          Circle().width(9).height(9).fill('#FF5A5F')
          Circle().width(9).height(9).fill('#4F6BFF')
          Circle().width(9).height(9).fill('#2BC48A')
        }
      }
      .width(BALL_SIZE)
      .height(BALL_SIZE)
      .borderRadius(BALL_SIZE / 2)
      .backgroundColor('#4F6BFF')
      .shadow({ radius: 14, color: '#4F6BFF66', offsetX: 0, offsetY: 4 })
      .position({ x: this.x, y: this.y })
      .gesture(
        PanGesture()
          .onActionStart(() => {
            this.startX = this.x;
            this.startY = this.y;
            this.moved = false;
          })
          .onActionUpdate((event: GestureEvent) => {
            this.x = Math.max(-HALF, Math.min(this.startX + event.offsetX, this.screenW - HALF));
            this.y = Math.max(0, Math.min(this.startY + event.offsetY, this.screenH - BALL_SIZE));
            if (Math.abs(event.offsetX) > 6 || Math.abs(event.offsetY) > 6) {
              this.moved = true;
            }
          })
          .onActionEnd(() => {
            if (this.moved) {
              this.snap();
            } else {
              this.menuOpen = !this.menuOpen;
            }
          })
      )

      // 调色菜单
      if (this.menuOpen) {
        Column() {
          Text('背景颜色')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1A1D2E')
          Text('选择软件整体背景色')
            .fontSize(11)
            .fontColor('#8A90A6')
            .margin({ top: 2 })

          Row({ space: 8 }) {
            this.ColorDot(BG_COLORS[0])
            this.ColorDot(BG_COLORS[1])
            this.ColorDot(BG_COLORS[2])
            this.ColorDot(BG_COLORS[3])
          }
          .margin({ top: 12 })

          Row({ space: 8 }) {
            this.ColorDot(BG_COLORS[4])
            this.ColorDot(BG_COLORS[5])
            this.ColorDot(BG_COLORS[6])
            this.ColorDot(BG_COLORS[7])
          }
          .margin({ top: 8 })

          Row()
            .width('100%')
            .height(1)
            .backgroundColor('#E8EDFF')
            .margin({ top: 12, bottom: 2 })

          Column() {
            Text('任务卡片背景色')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1A1D2E')
            Text('修改任务卡片的底色')
              .fontSize(11)
              .fontColor('#8A90A6')
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          Row({ space: 8 }) {
            this.TaskCardColorDot(TASK_CARD_COLORS[0])
            this.TaskCardColorDot(TASK_CARD_COLORS[1])
            this.TaskCardColorDot(TASK_CARD_COLORS[2])
            this.TaskCardColorDot(TASK_CARD_COLORS[3])
          }
          .margin({ top: 8 })

          Row({ space: 8 }) {
            this.TaskCardColorDot(TASK_CARD_COLORS[4])
            this.TaskCardColorDot(TASK_CARD_COLORS[5])
            this.TaskCardColorDot(TASK_CARD_COLORS[6])
            this.TaskCardColorDot(TASK_CARD_COLORS[7])
          }
          .margin({ top: 6 })

          Row()
            .width('100%')
            .height(1)
            .backgroundColor('#E8EDFF')
            .margin({ top: 12, bottom: 2 })

          Column() {
            Text('背景图案')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1A1D2E')
            Text(`当前：${PATTERN_NAMES[this.patternIndex]}`)
              .fontSize(11)
              .fontColor('#8A90A6')
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          Row({ space: 6 }) {
            this.PatternTile(0)
            this.PatternTile(1)
            this.PatternTile(2)
            this.PatternTile(3)
          }
          .margin({ top: 8 })

          Row({ space: 6 }) {
            this.PatternTile(4)
            this.PatternTile(5)
            this.PatternTile(6)
          }
          .margin({ top: 6 })
        }
        .width(220)
        .padding(14)
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .shadow({ radius: 18, color: '#1A1D2E33', offsetX: 0, offsetY: 6 })
        .position({ x: this.menuX(), y: this.menuY() })
        .onClick(() => {})
      }
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestBehavior.Transparent)
  }
}
