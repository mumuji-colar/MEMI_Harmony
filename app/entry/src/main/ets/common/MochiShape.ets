import { PathShape } from '@kit.ArkUI';
import { cleanCornerRadiusFor } from './MochiTokens';
import { theme } from './MochiTheme';

/**
 * mochi 圆角。
 *
 * 关键决策（来自 Android 侧 neriRoundedShape 的实现注释）：
 * - **普通圆角**（borderRadius）用于绝大多数 UI：卡片、按钮、菜单、对话框、列表项。
 *   原因是连续圆角的自定义路径在列表滚动时会触发每帧的软件路径遮罩上传，导致掉帧。
 * - **连续圆角**（本文件的 mochiRectCommands）只用于封面这类静态元素。
 */

/* ───────────────── 连续圆角（仅封面用） ───────────────── */

// corner tile 长度 = 半径 × 该系数；1.0 会退化成圆弧
const CONTINUOUS_CORNER_EXTENSION: number = 1.1;
// 三次贝塞尔控制点比率，决定“苹果式”的连续曲率
const CONTINUOUS_CORNER_CONTROL: number = 0.643;

function nf(v: number): string {
  return (Math.round(v * 100) / 100).toString();
}

/**
 * 生成连续曲率圆角矩形的路径命令（单位 px）。
 * 算法与 Android 侧 miuix-squircle 一致：直边 + 每角一段三次贝塞尔。
 */
export function mochiRectCommands(widthPx: number, heightPx: number, radiusPx: number): string {
  const w = Math.max(0, widthPx);
  const h = Math.max(0, heightPx);
  if (w <= 0 || h <= 0) {
    return '';
  }
  const halfMin = Math.min(w, h) * 0.5;
  const ext = Math.min(Math.max(CONTINUOUS_CORNER_EXTENSION, 1), 2);
  const handle = 1 - CONTINUOUS_CORNER_CONTROL;
  const tile = (r: number): number => Math.min(Math.max(0, r * ext), halfMin);

  const t = tile(radiusPx);
  if (t <= 0) {
    return `M0 0 L${nf(w)} 0 L${nf(w)} ${nf(h)} L0 ${nf(h)} Z`;
  }

  const parts: string[] = [];
  parts.push(`M${nf(t)} 0`);
  parts.push(`L${nf(w - t)} 0`);
  parts.push(`C${nf(w - t * handle)} 0 ${nf(w)} ${nf(t * handle)} ${nf(w)} ${nf(t)}`);
  parts.push(`L${nf(w)} ${nf(h - t)}`);
  parts.push(`C${nf(w)} ${nf(h - t * handle)} ${nf(w - t * handle)} ${nf(h)} ${nf(w - t)} ${nf(h)}`);
  parts.push(`L${nf(t)} ${nf(h)}`);
  parts.push(`C${nf(t * handle)} ${nf(h)} 0 ${nf(h - t * handle)} 0 ${nf(h - t)}`);
  parts.push(`L0 ${nf(t)}`);
  parts.push(`C0 ${nf(t * handle)} ${nf(t * handle)} 0 ${nf(t)} 0`);
  parts.push('Z');
  return parts.join(' ');
}

/** 方形封面用：传入 vp 尺寸 */
export function mochiSquircle(sizeVp: number, radiusVp: number): PathShape {
  // PathShape 的命令单位是 px：传 vp 会让路径缩成 1/密度，图片被裁成小方块
  const px = vp2px(sizeVp);
  return new PathShape({ commands: mochiRectCommands(px, px, vp2px(radiusVp)) });
}

/* ───────────────── 通用容器 ───────────────── */

/**
 * 带底色、描边与背景模糊的容器。
 *
 * 用普通圆角（borderRadius），不是连续曲率——见文件头说明。
 * 用法：MochiSurface({ radius: 20 }) { Column() { ... } }
 */
@ComponentV2
export struct MochiSurface {
  @Param radius: number = 20;
  /** 留空则按当前风格取色：Clean 半透明、Material 实心 tonal */
  @Param fillColor: string = '';
  @Param strokeColor: string = '';
  /** -1 表示按风格取（Clean 1、Material 0） */
  @Param strokeWidth: number = -1;
  /** 容器宽度百分比。弹窗要留边距，所以不能固定 100 */
  @Param widthPercent: number = 100;
  /** 背景模糊强度，0 表示不模糊 */
  @Param backdrop: number = 0;
  @BuilderParam content: () => void;

  build() {
    Column() {
      this.content()
    }
    .width(`${this.widthPercent}%`)
    .borderRadius(cleanCornerRadiusFor(this.radius))
    .backgroundColor(this.fillColor.length > 0 ? this.fillColor : theme.cardFill())
    .backdropBlur(this.backdrop > 0 ? this.backdrop : 0)
    .borderWidth(this.strokeWidth >= 0 ? this.strokeWidth : theme.cardStrokeWidth())
    .borderColor(this.strokeColor.length > 0 ? this.strokeColor : theme.cardStroke())
    .clip(true)
    // 切换风格/深浅色时，圆角与底色做补间，不要生硬跳变
    .animation({ duration: 220, curve: Curve.EaseInOut })
  }
}
