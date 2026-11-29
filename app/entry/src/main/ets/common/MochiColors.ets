/**
 * mochi 语义色。
 *
 * 第一版只做静态深色基线 + 种子色（accent）生成，不做壁纸动态取色。
 * 明暗判定看色板 background 的 WCAG 相对亮度，而不是系统深浅色状态——
 * App 支持用户手选深色，跟系统浅色时取反会取错。
 */

/** sRGB 通道线性化 */
function channel(c: number): number {
  const v = c / 255;
  return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
}

function hexByte(hex: string, index: number): number {
  return parseInt(hex.substring(index, index + 2), 16);
}

/** WCAG 相对亮度，0 黑 1 白 */
export function relativeLuminance(hex: string): number {
  const h = hex.replace('#', '');
  const rgb = h.length === 8 ? h.substring(2) : h;
  return 0.2126 * channel(hexByte(rgb, 0)) + 0.7152 * channel(hexByte(rgb, 2))
    + 0.0722 * channel(hexByte(rgb, 4));
}

/** 阈值 0.5：看最终底色，不看系统主题 */
export function isDarkScheme(background: string): boolean {
  return relativeLuminance(background) < 0.5;
}

/** 给 #RRGGBB 加透明度，返回 #AARRGGBB */
export function withAlpha(hex: string, alpha: number): string {
  const a = Math.round(Math.max(0, Math.min(1, alpha)) * 255).toString(16).toUpperCase();
  const aa = a.length < 2 ? `0${a}` : a;
  return `#${aa}${hex.replace('#', '').substring(0, 6)}`;
}

/**
 * 语义色槽位。primary 系列跟随用户选的主题色，其余是深色基线。
 * 用法：MoColors.onSurface / MoColors.primary(settings.accent())
 */
export class MoColors {
  /* 页面底色渐变（首页背景三停靠点） */
  static readonly pageTop: string = '#151312';
  static readonly pageMid: string = '#221D1B';
  static readonly pageBottom: string = '#191513';
  /** 播放页更深的底色 */
  static readonly pageDeep: string = '#1A1512';
  static readonly pageDeepest: string = '#12100F';
  /** 播放页封面暗层叠加 */
  static readonly surfaceOverlay: string = '#241D1A';
  /** 弹窗/面板实心底 */
  static readonly dialogSurface: string = '#2E2521';
  /** 主题色上的文字 */
  static readonly onAccent: string = '#1E1A18';

  /* 遮罩：轻 / 中 / 强 / 对话框 */
  static readonly scrimMid: string = '#66000000';
  static readonly scrimStrong: string = '#99000000';
  static readonly scrimDialog: string = '#CC000000';

  /* 底色与容器：四档递进，越靠下越亮 */
  static readonly surface: string = '#151312';
  static readonly surfaceDim: string = '#191513';
  static readonly surfaceContainerLowest: string = '#1B1716';
  static readonly surfaceContainerLow: string = '#221D1B';
  static readonly surfaceContainer: string = '#262120';
  static readonly surfaceContainerHigh: string = '#2A2523';
  static readonly surfaceContainerHighest: string = '#2E2825';

  /* 前景 */
  static readonly onSurface: string = '#F5EDE8';
  static readonly onSurfaceVariant: string = '#A0938B';
  static readonly onSurfaceFaint: string = '#7A6A62';

  /* 描边 */
  static readonly outline: string = '#4A403A';
  static readonly outlineVariant: string = '#332C28';

  /* 状态 */
  static readonly error: string = '#FF6B6B';
  static readonly onError: string = '#1E1A18';

  /* 弹出层遮罩 */
  static readonly scrim50: string = '#80000000';
  static readonly scrim30: string = '#4D000000';

  /** 主题色 */
  static primary(accent: string): string {
    return accent;
  }

  /** 主题色上的文字：深色 */
  static onPrimary(): string {
    return '#1E1A18';
  }

  /** 主题色 18% 底，用于选中块、标签底 */
  static primaryContainer(accent: string): string {
    return withAlpha(accent, 0.18);
  }

  /** 主题色 10% 底，用于更淡的强调底 */
  static primarySoft(accent: string): string {
    return withAlpha(accent, 0.10);
  }

  /** 输入框/开关底槽：onSurface 6%（Clean） */
  static get fill(): string {
    return withAlpha(MoColors.onSurface, 0.06);
  }

  /** 稍强的填充：chip、次级按钮底（onSurface 12%） */
  static readonly fillStrong: string = '#1FFFFFFF';

  /** 输入框聚焦边框：primary 50% */
  static focusBorder(accent: string): string {
    return withAlpha(accent, 0.5);
  }

  /** 分割线：onSurface 6% */
  static get hairline(): string {
    return withAlpha(MoColors.onSurface, 0.06);
  }

  /** 卡片：深色下比底亮一档，半透明压住背景 */
  static get card(): string {
    return withAlpha(MoColors.onSurface, 0.05);
  }

  /** 封面占位 */
  static get coverPlaceholder(): string {
    return withAlpha(MoColors.onSurface, 0.08);
  }
}
