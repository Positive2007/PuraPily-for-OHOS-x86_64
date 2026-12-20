import { GlassMaterial } from '../utils/GlassMaterial';

/** 回到顶部悬浮按钮（API 23 降级版）：无 systemMaterial 沉浸光感材质，改用系统磨砂 + 半透明底色。 */
@Component
export struct DynamicBackToTopButton {
  @Prop color: ResourceColor = Color.White;
  @Prop hostWidth: number = 0;
  @Prop hostHeight: number = 0;
  @Prop buttonX: number = 0;
  @Prop buttonY: number = 0;
  @Prop shown: boolean = false;
  @Prop buttonScale: number = 1;
  @StorageLink('isDarkMode') dark: boolean = true;
  onButtonTouch: (event: TouchEvent) => void = () => {};
  @State private pressed: boolean = false;

  @Builder
  private icon() {
    Image($r('app.media.chevron_down')).width(20).height(20)
      .fillColor(this.color).rotate({ angle: 180 }).hitTestBehavior(HitTestMode.None)
  }

  private touchRegion(event: TouchEvent): HitTestMode {
    if (!this.shown || event.touches.length === 0) return HitTestMode.None;
    const point = event.touches[0];
    // The scope fills the viewport, but only the real 48vp button owns a touch stream.
    return point.x >= this.buttonX && point.x <= this.buttonX + 48 &&
      point.y >= this.buttonY && point.y <= this.buttonY + 48
      ? HitTestMode.BLOCK_HIERARCHY : HitTestMode.None;
  }

  @Builder
  private nativeButton() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column() {
        Row().width(1).height(this.buttonY).flexShrink(0)
        Row() {
          Row().width(this.buttonX).height(1).flexShrink(0)
          Button({ type: ButtonType.Normal, stateEffect: false }) { this.icon() }.width(48).height(48)
            .padding(0)
            .backgroundColor(GlassMaterial.fallbackColor('staticControl', this.dark))
            .borderRadius(24)
            .backgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THIN)
            .scale({ x: this.shown ? this.buttonScale * (this.pressed ? 0.96 : 1) : 0,
              y: this.shown ? this.buttonScale * (this.pressed ? 0.96 : 1) : 0 })
            .opacity(this.shown ? 1 : 0)
            .animation({ expectedFrameRateRange: { min: 60, max: 120, expected: 120 }, duration: 160, curve: Curve.EaseOut })
            .hitTestBehavior(HitTestMode.None)
            .id('dynamic-backtop-light-source').accessibilityText('回到顶部')
        }.width(this.hostWidth).height(48).flexShrink(0)
      }.width(this.hostWidth).height(this.hostHeight).alignItems(HorizontalAlign.Start)
        .hitTestBehavior(HitTestMode.None)
      Row().width(this.hostWidth).height(this.hostHeight)
        .opacity(0)
        .hitTestBehavior(this.shown ? HitTestMode.BLOCK_HIERARCHY : HitTestMode.None)
        .onTouchIntercept((event: TouchEvent) => this.touchRegion(event))
        .onTouch((event: TouchEvent) => {
          this.pressed = event.type === TouchType.Down || event.type === TouchType.Move;
          this.onButtonTouch(event);
        })
    }.width(this.hostWidth).height(this.hostHeight)
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      this.nativeButton()
    }.width(this.hostWidth).height(this.hostHeight).clip(false)
      .hitTestBehavior(HitTestMode.Transparent)
  }
}
