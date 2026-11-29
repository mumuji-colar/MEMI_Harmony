import { curves } from '@kit.ArkUI';

/**
 * mochi 设计令牌（Clean 风格）。
 *
 * 数值来自 Android 版 CleanTheme / neriRoundedShape：
 * 小半径在 Clean 下会被放大，因为连续曲率在小尺寸上感知不到。
 */

/** 形状令牌（vp） */
export class MochiShapes {
  /** 通用卡片 */
  static readonly card: number = 20;
  /** 分组容器、搜索框 */
  static readonly group: number = 22;
  /** 按钮、图标按钮：Clean 是全圆 */
  static readonly control: number = -1;
  /** 标签、筛选项：Clean 是全圆 */
  static readonly chip: number = -1;
  /** 小封面：连续圆角 */
  static readonly coverSmall: number = 10;
  /** 大封面：连续圆角 */
  static readonly coverLarge: number = 18;
  /** 对话框 */
  static readonly dialog: number = 30;
  /** 底部弹层（顶部两角） */
  static readonly sheet: number = 30;
  /** 下拉菜单 */
  static readonly menu: number = 18;
  /** 迷你播放条 */
  static readonly miniPlayer: number = 22;
}

/** 间距令牌（vp） */
export class MochiSpace {
  static readonly pagePadding: number = 20;
  static readonly sectionSpacing: number = 28;
  /** 分割线透明度；0 表示不画 */
  static readonly hairlineAlpha: number = 0.06;
}

/** 动效曲线 */
export class MochiCurves {
  static emphasized(): ICurve {
    return curves.cubicBezierCurve(0.2, 0, 0, 1);
  }

  static emphasizedDecelerate(): ICurve {
    return curves.cubicBezierCurve(0.05, 0.7, 0.1, 1);
  }

  static emphasizedAccelerate(): ICurve {
    return curves.cubicBezierCurve(0.3, 0, 0.8, 0.15);
  }

  static smoothInOut(): ICurve {
    return curves.cubicBezierCurve(0.45, 0, 0.15, 1);
  }

  static emphasizedAccelerateSoft(): ICurve {
    return curves.cubicBezierCurve(0.55, 0, 0.3, 1);
  }
}

/**
 * Clean 风格的圆角换算：Material 半径 → Clean 半径。
 * 4 以下 +2、16 以下 +4、24 以下 +2，再大保持不变。
 */
export function cleanCornerRadiusFor(materialRadius: number): number {
  if (materialRadius <= 0) {
    return 0;
  }
  if (materialRadius <= 4) {
    return materialRadius + 2;
  }
  if (materialRadius <= 16) {
    return materialRadius + 4;
  }
  if (materialRadius <= 24) {
    return materialRadius + 2;
  }
  return materialRadius;
}
