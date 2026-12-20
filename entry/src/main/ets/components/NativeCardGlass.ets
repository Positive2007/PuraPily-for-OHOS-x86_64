/**
 * 卡片玻璃材质（API 23 降级版）。
 * API 23（KaihongOS）没有 @kit.ArkUI 的 uiMaterial / systemMaterial：
 * 原沉浸光感卡片材质（26.0.0）不可用，统一降级为系统磨砂 + 半透明染色。
 */
@Component
export struct NativeCardGlass {
  @Prop surfaceWidth: number = 0;
  @Prop surfaceHeight: number = 0;
  @Prop opaqueCoverHeight: number = 0;
  @Prop opaqueCoverWidth: number = 0;
  @Prop radius: number = 4;
  @Prop clearGlass: boolean = false;
  @Prop otherCards: boolean = false;
  @StorageLink('isDarkMode') dark: boolean = true;
  @StorageLink('videoCardGlassThickness') thickness: string = 'thin';
  @StorageLink('videoCardGlassTint') tintEnabled: boolean = true;
  @StorageLink('videoCardGlassInvert') invertEnabled: boolean = false;
  @StorageLink('otherCardGlassThickness') otherThickness: string = 'thick';
  @StorageLink('otherCardGlassTint') otherTintEnabled: boolean = true;
  @StorageLink('otherCardGlassInvert') otherInvertEnabled: boolean = false;
  @StorageLink('nativeCardLightActive') externalLightActive: boolean = false;

  private tintColor(): ResourceColor {
    const tintOn = this.otherCards ? this.otherTintEnabled : this.tintEnabled;
    if (this.clearGlass || !tintOn) return Color.Transparent;
    return this.dark ? '#2017181A' : '#20FFFFFF';
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      if (this.surfaceWidth > 0 && this.surfaceHeight > 0) {
        Column().width(this.surfaceWidth).height(this.surfaceHeight).borderRadius(this.radius)
          .backgroundBlurStyle(BlurStyle.COMPONENT_THIN)
          .backgroundColor(this.tintColor())
      }
    }.width(this.surfaceWidth).height(this.surfaceHeight).clip(false)
      .hitTestBehavior(HitTestMode.None).accessibilityLevel('no-hide-descendants')
  }
}
