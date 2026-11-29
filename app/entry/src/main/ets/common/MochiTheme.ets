import { withAlpha, MoColors, setDarkMode } from './MochiColors';

/**
 * 风格切换：Material / Clean。
 *
 * ArkTS 没有 Compose 的 CompositionLocal，这里用一个全局单例 + @Trace，
 * 页面在 build 里读 theme.xxx() 就会自动重建。
 */

export enum MochiUiStyle {
  Material = 0,
  Clean = 1
}

@ObservedV2
export class MochiStyleState {
  @Trace style: number = MochiUiStyle.Clean;
  @Trace dark: boolean = true;
}

export class MochiTheme {
  private state: MochiStyleState;

  constructor(state: MochiStyleState) {
    this.state = state;
  }

  get isClean(): boolean {
    return this.state.style === MochiUiStyle.Clean;
  }

  get isDark(): boolean {
    return this.state.dark;
  }

  setDark(v: boolean): void {
    this.state.dark = v;
    setDarkMode(v);
  }

  setStyle(v: number): void {
    this.state.style = v === MochiUiStyle.Material ? MochiUiStyle.Material : MochiUiStyle.Clean;
  }

  /* 形状：Clean 更圆、Material 更紧凑 */
  card(): number {
    return this.isClean ? 20 : 16;
  }

  group(): number {
    return this.isClean ? 22 : 24;
  }

  dialog(): number {
    return this.isClean ? 30 : 28;
  }

  sheet(): number {
    return this.isClean ? 30 : 28;
  }

  menu(): number {
    return this.isClean ? 18 : 16;
  }

  miniPlayer(): number {
    return this.isClean ? 22 : 24;
  }

  /** 封面永远是连续圆角，只是半径不同 */
  coverSmall(): number {
    return 10;
  }

  coverLarge(): number {
    return this.isClean ? 18 : 16;
  }

  /** 按钮、图标按钮：Clean 是全圆 */
  control(size: number): number {
    return this.isClean ? size / 2 : 16;
  }

  /** 标签、筛选项：Clean 是全圆 */
  /** Clean 返回一个超大值，交给系统按实际高度裁成胶囊；Material 固定 12 */
  chip(): number {
    return this.isClean ? 999 : 12;
  }

  /* 容器：Clean 用半透明 + 细描边，Material 用实心 tonal 面 + 无描边 */
  cardFill(): string {
    return this.isClean ? MoColors.glassCard : MoColors.solidCard;
  }

  cardStroke(): string {
    return this.isClean ? MoColors.glassCardStroke : MoColors.solidCardStroke;
  }

  cardStrokeWidth(): number {
    return this.isClean ? 1 : 0;
  }

  /* 底部导航：Clean 是悬浮胶囊，Material 是通栏 Surface */
  navHeight(): number {
    return this.isClean ? 64 : 80;
  }

  navRadius(): number {
    return this.isClean ? 32 : 0;
  }

  navFill(): string {
    return this.isClean ? '#00000000' : MoColors.navSurface;
  }

  navBlur(): boolean {
    return this.isClean;
  }

  /* 间距 */
  pagePadding(): number {
    return this.isClean ? 20 : 16;
  }

  sectionSpacing(): number {
    return this.isClean ? 28 : 20;
  }

  /* 分割线：Material 不画 */
  hairlineAlpha(): number {
    return this.isClean ? 0.06 : 0;
  }

  hairline(): string {
    return withAlpha(MoColors.onSurface, this.hairlineAlpha());
  }

  /** 按压是否缩放 */
  pressScale(): boolean {
    return this.isClean;
  }
}

export const mochiStyle = new MochiStyleState();
export const theme = new MochiTheme(mochiStyle);
