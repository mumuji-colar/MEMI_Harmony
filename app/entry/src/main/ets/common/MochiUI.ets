import { curves } from '@kit.ArkUI';
import { settings } from '../service/SettingsService';
import { theme } from './MochiTheme';

/**
 * 自绘控件：开关、滑块、分段控件。
 *
 * 两套形制由 MochiTheme 决定：
 * - Clean（mochi）：Switch 64×28 / 滑块 38×24 / Segmented 36 高胶囊
 * - Material 3：Switch 52×32 / 滑块 20 圆点 / Segmented 40 高描边
 */

/** 形状刻度，对应 mochi 的 MochiShapes */
export class MochiRadius {
  static readonly XS: number = 4;
  static readonly S: number = 8;
  static readonly M: number = 12;
  static readonly L: number = 16;
  static readonly XL: number = 20;
  static readonly XXL: number = 28;
  static readonly XXXL: number = 32;
  static readonly HUGE: number = 48;
}

/** mochi 的弹簧预设 */
export class MochiSpring {
  static smooth(): ICurve {
    return curves.springMotion(0.32, 0.88);
  }

  static crisp(): ICurve {
    return curves.springMotion(0.3, 0.9);
  }

  static snappy(): ICurve {
    return curves.springMotion(0.24, 0.80);
  }

  static bouncy(): ICurve {
    return curves.springMotion(0.29, 0.70);
  }

  static follow(): ICurve {
    return curves.springMotion(0.36, 0.68);
  }
}

/* Clean 的底槽与滑块 */
const TRACK_OFF: string = '#3DFFFFFF';
const THUMB: string = '#FFFFFF';
/* Material 的底槽、未选中滑块、描边 */
const M3_TRACK_OFF: string = '#4A403A';
const M3_THUMB_OFF: string = '#8A7F79';
const M3_ON_PRIMARY: string = '#1E1A18';
const M3_OUTLINE: string = '#3F3733';

@ComponentV2
export struct MochiSwitch {
  @Param isOn: boolean = false;
  @Event onToggle: (value: boolean) => void = (value: boolean) => {
  };

  @Local pressed: boolean = false;
  /** 自身维护的显示状态：父级参数不会因为 @Builder 缓存而刷新，先本地乐观更新 */
  @Local visual: boolean = false;

  aboutToAppear(): void {
    this.visual = this.isOn;
  }

  @Monitor('isOn')
  onIsOnChanged(): void {
    this.visual = this.isOn;
  }

  private trackW(): number {
    return theme.isClean ? 64 : 52;
  }

  private trackH(): number {
    return theme.isClean ? 28 : 32;
  }

  private thumbW(): number {
    return theme.isClean ? 38 : 24;
  }

  private thumbH(): number {
    return theme.isClean ? 24 : 24;
  }

  private inset(): number {
    return theme.isClean ? 2 : 4;
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Row()
        .width(this.trackW())
        .height(this.trackH())
        .borderRadius(this.trackH() / 2)
        .backgroundColor(this.visual
          ? settings.accent()
          : (theme.isClean ? TRACK_OFF : M3_TRACK_OFF))

      // Material 的滑块在开启态用 onPrimary 深色，压在主题色轨道上
      Row()
        .width(this.thumbW())
        .height(this.thumbH())
        .borderRadius(this.thumbH() / 2)
        .backgroundColor(theme.isClean
          ? THUMB
          : (this.visual ? M3_ON_PRIMARY : M3_THUMB_OFF))
        .shadow({ radius: theme.isClean ? 6 : 0, color: '#38000000', offsetX: 0, offsetY: 2 })
        .scale({ x: this.pressed ? 1.06 : 1, y: this.pressed ? 1.06 : 1 })
        .translate({
          x: this.visual
            ? this.trackW() - this.thumbW() - this.inset()
            : this.inset(),
          y: (this.trackH() - this.thumbH()) / 2
        })
        .animation({ curve: MochiSpring.follow(), duration: 360 })
    }
    .width(this.trackW())
    .height(this.trackH())
    .onTouch((event: TouchEvent) => {
      // 按下只做缩放反馈，抬手才切换；不能同时挂 onClick，Down 改状态会打断手势
      if (event.type === TouchType.Down) {
        this.pressed = true;
      } else if (event.type === TouchType.Up) {
        this.pressed = false;
        this.visual = !this.visual;
        this.onToggle(this.visual);
      } else if (event.type === TouchType.Cancel) {
        this.pressed = false;
      }
    })
  }
}

@ComponentV2
export struct MochiSlider {
  @Param value: number = 0;
  @Param min: number = 0;
  @Param max: number = 100;
  @Param showValue: boolean = false;
  @Param valueText: string = '';
  @Event onChange: (value: number) => void = (value: number) => {
  };
  @Event onChangeEnd: (value: number) => void = (value: number) => {
  };

  @Local barWidth: number = 0;
  @Local dragging: boolean = false;
  @Local dragValue: number = 0;

  private static readonly HEIGHT: number = 44;

  private ratio(): number {
    const span = this.max - this.min;
    if (span <= 0) {
      return 0;
    }
    const v = this.dragging ? this.dragValue : this.value;
    return Math.max(0, Math.min(1, (v - this.min) / span));
  }

  private thumbW(): number {
    return theme.isClean ? 38 : 20;
  }

  private thumbH(): number {
    return theme.isClean ? 24 : 20;
  }

  private trackH(): number {
    return theme.isClean ? 6 : 4;
  }

  private travel(): number {
    return Math.max(1, this.barWidth - this.thumbW());
  }

  private fromX(x: number): number {
    const r = Math.max(0, Math.min(1, x / this.travel()));
    return this.min + r * (this.max - this.min);
  }

  build() {
    Row({ space: 10 }) {
      Stack({ alignContent: Alignment.TopStart }) {
        // 底轨
        Row()
          .width('100%')
          .height(this.trackH())
          .borderRadius(this.trackH() / 2)
          .backgroundColor(theme.isClean ? TRACK_OFF : M3_TRACK_OFF)
          .position({ x: 0, y: (MochiSlider.HEIGHT - this.trackH()) / 2 })

        // 已走过的部分
        Row()
          .width(Math.max(0, this.ratio() * this.travel() + this.thumbW() / 2))
          .height(this.trackH())
          .borderRadius(this.trackH() / 2)
          .backgroundColor(settings.accent())
          .position({ x: 0, y: (MochiSlider.HEIGHT - this.trackH()) / 2 })

        // 滑块：Clean 是竖椭圆，Material 是圆点
        Row()
          .width(this.thumbW())
          .height(this.thumbH())
          .borderRadius(this.thumbH() / 2)
          .backgroundColor(theme.isClean ? THUMB : settings.accent())
          .shadow({ radius: theme.isClean ? 8 : 0, color: '#40000000', offsetX: 0, offsetY: 2 })
          .scale({
            x: this.dragging ? (theme.isClean ? 1.06 : 1.15) : 1,
            y: this.dragging ? (theme.isClean ? 1.08 : 1.15) : 1
          })
          .position({ x: this.ratio() * this.travel(), y: (MochiSlider.HEIGHT - this.thumbH()) / 2 })
          .animation({ curve: MochiSpring.follow(), duration: 320 })
      }
      .layoutWeight(1)
      .height(MochiSlider.HEIGHT)
      .hitTestBehavior(HitTestMode.None)
      .onAreaChange((oldValue: Area, newValue: Area) => {
        this.barWidth = Number(newValue.width);
      })

      if (this.showValue) {
        Text(this.valueText.length > 0 ? this.valueText : `${Math.round(this.value)}`)
          .fontSize(11)
          .fontColor(settings.accent())
          .width(46)
          .textAlign(TextAlign.End)
      }
    }
    .width('100%')
    .onTouch((event: TouchEvent) => {
      if (event.touches.length === 0) {
        return;
      }
      const x = event.touches[0].x;
      if (event.type === TouchType.Down) {
        this.dragging = true;
        this.dragValue = this.fromX(x);
        this.onChange(this.dragValue);
      } else if (event.type === TouchType.Move) {
        this.dragValue = this.fromX(x);
        this.onChange(this.dragValue);
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.dragValue = this.fromX(x);
        this.onChange(this.dragValue);
        this.onChangeEnd(this.dragValue);
        this.dragging = false;
      }
    })
  }
}

@ComponentV2
export struct MochiSegmented {
  @Param items: string[] = [];
  @Param index: number = 0;
  @Event onSelect: (index: number) => void = (index: number) => {
  };

  @Local barWidth: number = 0;

  private static readonly CLEAN_H: number = 36;
  private static readonly M3_H: number = 40;
  private static readonly INSET: number = 2;

  private segWidth(): number {
    const n = this.items.length;
    if (n <= 0 || this.barWidth <= 0) {
      return 0;
    }
    const inner = theme.isClean ? this.barWidth - MochiSegmented.INSET * 2 : this.barWidth;
    return inner / n;
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // Clean 是整块滑动的选中底；Material 用分段自己的填充色，不滑动
      if (theme.isClean) {
        Row()
          .width(this.segWidth())
          .height(MochiSegmented.CLEAN_H - MochiSegmented.INSET * 2)
          .borderRadius(16)
          .backgroundColor(settings.accentSoft(0.20))
          .borderWidth(1)
          .borderColor(settings.accentSoft(0.32))
          .translate({
            x: MochiSegmented.INSET + this.index * this.segWidth(),
            y: MochiSegmented.INSET
          })
          .animation({ curve: MochiSpring.snappy(), duration: 420 })
      }

      Row() {
        ForEach(this.items, (label: string, i: number) => {
          Text(label)
            .fontSize(13)
            .fontWeight(this.index === i ? FontWeight.Medium : FontWeight.Normal)
            .fontColor(this.index === i ? settings.accent() : '#B8FFFFFF')
            .textAlign(TextAlign.Center)
            .height(theme.isClean ? MochiSegmented.CLEAN_H : MochiSegmented.M3_H)
            .layoutWeight(1)
            .borderRadius(theme.isClean ? 0 : 18)
            .backgroundColor(theme.isClean
              ? Color.Transparent
              : (this.index === i ? settings.accentSoft(0.20) : Color.Transparent))
            .onClick(() => {
              this.onSelect(i);
            })
        }, (label: string, i: number) => `${label}_${i}`)
      }
      .width('100%')
      .padding({ left: theme.isClean ? MochiSegmented.INSET : 0, right: theme.isClean ? MochiSegmented.INSET : 0 })
    }
    .width('100%')
    .height(theme.isClean ? MochiSegmented.CLEAN_H : MochiSegmented.M3_H)
    .borderRadius(theme.isClean ? 18 : 20)
    .borderWidth(theme.isClean ? 0 : 1)
    .borderColor(theme.isClean ? '#00000000' : M3_OUTLINE)
    .backgroundColor(theme.isClean ? TRACK_OFF : '#00000000')
    .onAreaChange((oldValue: Area, newValue: Area) => {
      this.barWidth = Number(newValue.width);
    })
  }
}
