// ImmersiveLightWrapper.ets - 沉浸光感包裹组件（API 23 降级版）
// API 23（KaihongOS）没有 uiMaterial（systemMaterial）与 @kit.UIDesignKit 的 hdsEffect 点光源：
// 统一走系统磨砂（backgroundBlurStyle / backdropBlur）+ 半透明底色降级路径。
import { GlassMaterial } from '../utils/GlassMaterial';

@ComponentV2
export struct ImmersiveLightWrapper {
  @BuilderParam content: () => void;
  @Param radius: number = 0; // wrapper 圆角
  @Param topRadius: number = -1; // 上圆角（-1=使用radius统一值）
  @Param bottomRadius: number = -1; // 下圆角（-1=使用radius统一值）
  @Param materialStyle: number = 0; // 材质厚度 0=ULTRA_THIN, 1=THIN, 2=REGULAR, 3=THICK, 4=ULTRA_THICK
  @Param lightHeight: number = 100; // 光源高度（API 23 无点光源，保留参数）
  @Param lightColor: ResourceColor = Color.White; // 光源颜色（保留参数）
  @Param lightIntensity: number = 2.5; // 目标光强（保留参数）
  @Param fixedHeight: number = 0; // 固定内容高度（0 = 自适应 wrap）
  @Param enableLight: boolean = true; // 是否启用按压点光源/追光（API 23 无点光源，保留参数）
  @Param showBorder: boolean = true; // 1vp 白边描边
  @Param enableBlur: boolean = true; // 是否启用降级路径 backdropBlur
  @Param fallbackColor: string = ''; // 自定义降级背景色
  @Param useSystemBlurFallback: boolean = false;
  @Param trySystemMaterial: boolean = false;

  private get effectiveTopRadius(): number {
    return this.topRadius >= 0 ? this.topRadius : this.radius;
  }

  private get effectiveBottomRadius(): number {
    return this.bottomRadius >= 0 ? this.bottomRadius : this.radius;
  }

  private get effectiveBorderRadius(): BorderRadiuses {
    return { topLeft: this.effectiveTopRadius, topRight: this.effectiveTopRadius, bottomLeft: this.effectiveBottomRadius, bottomRight: this.effectiveBottomRadius };
  }

  private get fallbackBgColor(): ResourceColor {
    if (this.fallbackColor !== '') {
      return this.fallbackColor;
    }
    if (this.materialStyle <= 0) {
      return '#12FFFFFF';
    } else if (this.materialStyle <= 2) {
      return '#90000000';
    }
    return '#99000000';
  }

  private get fallbackBlurRadius(): number {
    return this.materialStyle <= 0 ? 12 : 0;
  }

  build() {
    Stack() {
      this.content()
    }
    .height(this.fixedHeight > 0 ? this.fixedHeight : 'auto')
    .clip(true)
    .borderRadius(this.effectiveBorderRadius)
    .shadow({ radius: 36, color: '#10000000' })
    .backgroundColor(this.useSystemBlurFallback ? '#66000000' : this.fallbackBgColor)
    .backgroundBlurStyle(this.useSystemBlurFallback ? BlurStyle.COMPONENT_THICK : BlurStyle.NONE,
      { colorMode: ThemeColorMode.DARK })
    .border({ width: this.showBorder ? 1.5 : 0, color: '#33FFFFFF' })
    .backdropBlur(this.useSystemBlurFallback ? 0 : (this.enableBlur ? this.fallbackBlurRadius : 0))
  }
}
