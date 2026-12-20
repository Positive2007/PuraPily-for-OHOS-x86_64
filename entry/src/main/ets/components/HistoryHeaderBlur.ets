import { GlassMaterial } from '../utils/GlassMaterial';

/**
 * 顶栏背景模糊层（API 23 降级版）。
 * 原实现使用 @kit.UIDesignKit 的 HdsNavigation 渐变模糊标题栏（GRADIENT_BLUR）；
 * API 23（KaihongOS）没有 UIDesignKit，改为普通 Stack + 系统磨砂 + 半透明底色。
 */
@Component
export struct HistoryHeaderBlur {
  @Prop surfaceWidth: number = 0;
  @Prop surfaceHeight: number = 0;
  @StorageLink('isDarkMode') dark: boolean = true;

  build() {
    Stack()
      .width(this.surfaceWidth).height(this.surfaceHeight)
      .backgroundBlurStyle(GlassMaterial.fallbackBlur('header'))
      .backgroundColor(GlassMaterial.fallbackColor('header', this.dark))
      .hitTestBehavior(HitTestMode.None).accessibilityLevel('no-hide-descendants')
  }
}
