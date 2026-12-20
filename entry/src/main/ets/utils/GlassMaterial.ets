import { apiAvailable } from './KaiCompat';

/**
 * 第三类玻璃控件（顶栏、按钮、胶囊、菜单、设置项、输入框、弹层）的统一配方。
 *
 * API 23（KaihongOS）没有 @kit.ArkUI 的 uiMaterial（沉浸光感材质）与 @kit.UIDesignKit 的
 * hdsMaterial：supported() 恒为 false，create()/createWithStyle() 恒返回 null。
 * 所有调用点都走各自已有的降级分支（backgroundBlurStyle + backgroundColor）。
 *
 * 每个调用点必须新建独立实例：材质实例与挂载表面绑定，跨表面复用会让整组弹窗不显示。
 */
export type GlassKind = 'sheet' | 'panel' | 'menu' | 'control' | 'staticControl' | 'capsule' |
  'header' | 'headerRegular' | 'hint' | 'touch' | 'accent';

export interface GlassOverrides {
  tint?: ResourceColor;
  light?: ResourceColor;
  interactive?: boolean;
  inverted?: boolean;
  shadow?: boolean;
}

export interface GlassRecipe {
  style: number;
  tint?: ResourceColor;
  interactive?: boolean;
  shadow?: boolean;
  light?: ResourceColor | null;
  /** 是否开启原生反色。默认 false，只有前景使用 sys.color.font_primary 的控件才该开。 */
  inverted?: boolean;
}

export class GlassMaterial {
  static invertedFor(kind: GlassKind): boolean {
    return kind === 'capsule';
  }

  /** API 23 没有 uiMaterial（沉浸光感材质），统一按不支持处理，走降级配方。 */
  static supported(): boolean {
    return apiAvailable('26.0.0') && false;
  }

  /** API 23 无材质对象：恒返回 null（调用方已移除 systemMaterial 挂载）。 */
  static createWithStyle(_recipe: GlassRecipe): Object | null {
    return null;
  }

  /** API 23 无材质对象：恒返回 null。 */
  static create(_kind: GlassKind, _dark: boolean, _overrides?: GlassOverrides): Object | null {
    return null;
  }

  /** 不支持沉浸材质时的系统磨砂档位。 */
  static fallbackBlur(kind: GlassKind): BlurStyle {
    if (kind === 'control' || kind === 'staticControl' || kind === 'capsule' || kind === 'touch' || kind === 'accent') {
      return BlurStyle.COMPONENT_ULTRA_THIN;
    }
    if (kind === 'headerRegular') return BlurStyle.COMPONENT_REGULAR;
    return BlurStyle.COMPONENT_THICK;
  }

  /** 不支持沉浸材质时的底板色（控件沿用各自原有深浅配方）。 */
  static fallbackColor(kind: GlassKind, dark: boolean): ResourceColor {
    if (kind === 'panel') return dark ? '#E6202528' : '#E6F2F3F5';
    if (kind === 'header' || kind === 'headerRegular') return dark ? '#80202228' : '#80FFFFFF';
    if (kind === 'sheet' || kind === 'menu' || kind === 'hint') return dark ? '#171A1D' : '#FFFFFF';
    return dark ? '#80202528' : '#80FFFFFF';
  }
}
