/**
 * mochi 语义色，深/浅两套。
 *
 * 明暗由 App 自己的开关决定，不看系统主题——用户可以在浅色系统上手动选深色。
 * 页面在 build 里读这些属性，切换时因为 @Trace 变化会重建。
 */

/**
 * 明暗状态放在 @ObservedV2 里：颜色 getter 读 scheme.dark 时会被登记成依赖，
 * 纯模块变量做不到这一点，切换后页面不会重建。
 */
@ObservedV2
export class ColorScheme {
  @Trace dark: boolean = true;
}

export const scheme = new ColorScheme();

export function setDarkMode(v: boolean): void {
  scheme.dark = v;
}

export function isDarkMode(): boolean {
  return scheme.dark;
}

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

export function isDarkScheme(background: string): boolean {
  return relativeLuminance(background) < 0.5;
}

/** 给 #RRGGBB 加透明度，返回 #AARRGGBB */
export function withAlpha(hex: string, alpha: number): string {
  const a = Math.round(Math.max(0, Math.min(1, alpha)) * 255).toString(16).toUpperCase();
  const aa = a.length < 2 ? `0${a}` : a;
  return `#${aa}${hex.replace('#', '').substring(0, 6)}`;
}

/** 把颜色往黑里压，用于浅色模式下的文字/图标（橙字压米白底只有 2.3:1） */
function darken(hex: string, amount: number): string {
  const h = hex.replace('#', '');
  const r = Math.round(hexByte(h, 0) * (1 - amount));
  const g = Math.round(hexByte(h, 2) * (1 - amount));
  const b = Math.round(hexByte(h, 4) * (1 - amount));
  const two = (v: number): string => {
    const s = v.toString(16).toUpperCase();
    return s.length < 2 ? '0' + s : s;
  };
  return '#' + two(r) + two(g) + two(b);
}

export class MoColors {
  /* 页面底色渐变三停靠点 */
  static get pageTop(): string {
    return scheme.dark ? '#151312' : '#FBF7F4';
  }

  static get pageMid(): string {
    return scheme.dark ? '#221D1B' : '#F6EFE9';
  }

  static get pageBottom(): string {
    return scheme.dark ? '#191513' : '#FAF5F1';
  }

  static get pageDeep(): string {
    return scheme.dark ? '#1A1512' : '#F3ECE6';
  }

  static get pageDeepest(): string {
    return scheme.dark ? '#12100F' : '#EFE7E0';
  }

  /* 容器 */
  static get surface(): string {
    return scheme.dark ? '#151312' : '#FBF7F4';
  }

  static get surfaceDim(): string {
    return scheme.dark ? '#191513' : '#F3ECE6';
  }

  static get surfaceContainerLow(): string {
    return scheme.dark ? '#221D1B' : '#FFFFFF';
  }

  static get surfaceContainer(): string {
    return scheme.dark ? '#262120' : '#FCF8F5';
  }

  static get surfaceContainerHigh(): string {
    return scheme.dark ? '#2A2523' : '#F7F1EC';
  }

  static get surfaceOverlay(): string {
    return scheme.dark ? '#241D1A' : '#EDE4DC';
  }

  /* 前景 */
  static get onSurface(): string {
    return scheme.dark ? '#F5EDE8' : '#201B18';
  }

  static get onSurfaceVariant(): string {
    return scheme.dark ? '#A0938B' : '#6B5F57';
  }

  static get onSurfaceFaint(): string {
    return scheme.dark ? '#7A6A62' : '#6B5F57';
  }

  /* 描边 */
  static get outline(): string {
    return scheme.dark ? '#4A403A' : '#D9CEC5';
  }

  static get outlineVariant(): string {
    return scheme.dark ? '#332C28' : '#E7DDD5';
  }

  /* 状态 */
  static get error(): string {
    return scheme.dark ? '#FF6B6B' : '#C62828';
  }

  /* 弹窗/面板实心底 */
  static get dialogSurface(): string {
    return scheme.dark ? '#2E2521' : '#FFFFFF';
  }

  /** 主题色上的文字 */
  static get onAccent(): string {
    return '#241C18';
  }

  /* 遮罩 */
  static get scrimMid(): string {
    return scheme.dark ? '#66000000' : '#33000000';
  }

  static get scrimStrong(): string {
    return scheme.dark ? '#99000000' : '#66000000';
  }

  static get scrimDialog(): string {
    return scheme.dark ? '#CC000000' : '#66000000';
  }

  /** 悬浮胶囊的色调底（毛玻璃底下那一层） */
  static get navTint(): string {
    return scheme.dark ? '#38322E' : '#FBF6F2';
  }

  /** 导航栏实心底 */
  static get navSurface(): string {
    return scheme.dark ? '#1B1716' : '#FFFFFF';
  }

  /** 未选中的底槽（开关、分段、输入框） */
  static get trackOff(): string {
    return scheme.dark ? '#3DFFFFFF' : '#14000000';
  }

  /** 通用卡片底（Clean 的半透明卡） */
  static get card(): string {
    return MoColors.glassCard;
  }

  /** Clean 卡片：深色是半透明，浅色是白面 */
  static get glassCard(): string {
    return scheme.dark ? '#0DFFFFFF' : '#F2FFFFFF';
  }

  static get glassCardStroke(): string {
    return scheme.dark ? '#18FFFFFF' : '#C9E8DED6';
  }

  /** Material 卡片：实心 tonal */
  static get solidCard(): string {
    return scheme.dark ? '#1F1D1B' : '#FFFFFF';
  }

  static get solidCardStroke(): string {
    return scheme.dark ? '#00000000' : '#00000000';
  }

  /* 半透明填充（跟随前景色，不是白色） */
  static get fill(): string {
    return withAlpha(MoColors.onSurface, 0.06);
  }

  static get fillStrong(): string {
    return withAlpha(MoColors.onSurface, 0.12);
  }

  static get hairline(): string {
    return withAlpha(MoColors.onSurface, 0.06);
  }

  static get coverPlaceholder(): string {
    return withAlpha(MoColors.onSurface, 0.08);
  }

  /** 文字/图标用的主题色：浅色下压深到可读，深色下原样 */
  static textAccent(accent: string): string {
    return scheme.dark ? accent : darken(accent, 0.42);
  }

  /** Material 开关开启态的滑块：深色下用深滑块压亮橙轨，浅色下用白滑块 */
  static get switchThumbOn(): string {
    return scheme.dark ? '#1E1A18' : '#FFFFFF';
  }

  /** 主题色 */
  static primary(accent: string): string {
    return accent;
  }

  static onPrimary(): string {
    return MoColors.onAccent;
  }

  static primaryContainer(accent: string): string {
    return withAlpha(accent, 0.18);
  }

  static primarySoft(accent: string): string {
    return withAlpha(accent, 0.10);
  }

  static focusBorder(accent: string): string {
    return withAlpha(accent, 0.5);
  }
}
