import { GlassMaterial } from '../utils/GlassMaterial';

/** 评论操作菜单底板（API 23 降级版）：无 systemMaterial 沉浸光感材质，走磨砂 + 半透明底色。 */
@Component
export struct CommentMenuSurface {
  @Prop surfaceWidth: number = 0;
  @Prop surfaceHeight: number = 56;
  @Prop radius: number = 16;
  @Prop bottomExtension: number = 0;
  @Prop interactive: boolean = true;
  @Prop followTouchLight: boolean = false;
  @BuilderParam content: () => void;
  @StorageLink('isDarkMode') dark: boolean = true;

  private kind(): 'control' | 'panel' {
    return this.interactive ? 'control' : 'panel';
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      if (this.surfaceWidth > 0) {
        Stack({ alignContent: this.interactive ? Alignment.Center : Alignment.TopStart }) { this.content() }
          .width(this.surfaceWidth).height(this.surfaceHeight + this.bottomExtension).borderRadius(this.radius)
          .backgroundBlurStyle(GlassMaterial.fallbackBlur(this.kind()))
          .backgroundColor(GlassMaterial.fallbackColor(this.kind(), this.dark))
      }
    }.width(this.surfaceWidth).height(this.surfaceHeight + this.bottomExtension).clip(false)
  }
}
