import { GlassMaterial, GlassKind } from '../utils/GlassMaterial';

/**
 * 顶栏玻璃材质（API 23 降级版）。
 * API 23 没有 systemMaterial 沉浸光感材质，降级为系统磨砂 + 半透明底色。
 * materialStyle 由 uiMaterial.ImmersiveStyle 枚举改为字符串：'regular' / 'thick'。
 */
@Component
export struct NativeHeaderGlass {
  @Prop surfaceWidth: number = 0;
  @Prop materialStyle: string = 'thick';
  @Prop hideBottomEdge: boolean = false;
  @Prop surfaceHeight: number = 44;
  @Prop scopeId: string = 'header-native-scope';
  @StorageLink('isDarkMode') dark: boolean = true;

  private kind(): GlassKind {
    return this.materialStyle === 'regular' ? 'headerRegular' : 'header';
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column().width(this.surfaceWidth).height(this.surfaceHeight)
        .backgroundBlurStyle(GlassMaterial.fallbackBlur(this.kind()))
        .backgroundColor(GlassMaterial.fallbackColor(this.kind(), this.dark))
    }.width(this.surfaceWidth).height(this.surfaceHeight).clip(true)
      .hitTestBehavior(HitTestMode.None).accessibilityLevel('no-hide-descendants')
  }
}
