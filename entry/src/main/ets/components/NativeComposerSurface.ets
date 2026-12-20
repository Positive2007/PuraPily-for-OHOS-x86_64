import { GlassMaterial } from '../utils/GlassMaterial';

/** 输入/菜单底板（API 23 降级版）：无 systemMaterial 沉浸光感材质，走不透明/半透明底色降级。 */
@Component
export struct NativeComposerSurface {
  @Prop allCorners: boolean = false;
  @Prop active: boolean = true;
  @Prop rounding: number = 12;
  @Prop lowerRounding: number = 0;
  @BuilderParam content: () => void;
  @StorageLink('isDarkMode') dark: boolean = true;

  private surfaceColor(): ResourceColor {
    if (!this.active) return this.dark ? '#171A1D' : '#FFFFFF';
    return GlassMaterial.fallbackColor('panel', this.dark);
  }

  build() {
    Column() { this.content() }
      .width('100%').height(LayoutPolicy.fixAtIdealSize)
      .backgroundColor(this.surfaceColor())
      .backgroundBlurStyle(this.active ? GlassMaterial.fallbackBlur('panel') : BlurStyle.NONE)
      .borderRadius(this.allCorners ? this.rounding : {
        topLeft: this.rounding, topRight: this.rounding, bottomLeft: this.lowerRounding, bottomRight: this.lowerRounding })
  }
}
