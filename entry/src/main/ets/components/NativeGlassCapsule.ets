import { GlassMaterial } from '../utils/GlassMaterial';

/** 胶囊玻璃按钮（API 23 降级版）：无 systemMaterial 沉浸光感材质，改用系统磨砂 + 半透明底色。 */
@Component
export struct NativeGlassCapsule {
  @Prop capsuleWidth: number = 104;
  @Prop capsuleHeight: number = 46;
  @Prop cornerRadius: number = -1;
  @Prop colorInvert: boolean = true;
  @Prop applyShadow: boolean = true;
  @Prop overlayContent: boolean = false;
  @Prop allowAncestorGestures: boolean = false;
  @Prop nativePressFeedback: boolean = false;
  @Prop withinMaterialScope: boolean = false;
  onActivate?: () => void;
  @BuilderParam content: () => void;
  @StorageLink('isDarkMode') dark: boolean = true;

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Row() { this.content() }
        .width(this.capsuleWidth).height(this.capsuleHeight)
        .justifyContent(FlexAlign.Center)
        .borderRadius(this.cornerRadius >= 0 ? this.cornerRadius : this.capsuleHeight / 2)
        .backgroundBlurStyle(GlassMaterial.fallbackBlur('capsule'))
        .backgroundColor(GlassMaterial.fallbackColor('capsule', this.dark))
        .clip(true)
        .onClick(() => this.onActivate?.())
    }.width(this.capsuleWidth).height(this.capsuleHeight).clip(false)
  }
}
