import { GlassMaterial } from '../../utils/GlassMaterial';

/**
 * HdsMiniBarButton 浮动迷你栏按钮组件（API 23 降级版）
 *
 * 原实现基于 @kit.UIDesignKit 的 HdsTabs barFloatingStyle 系统材质（HarmonyOS 7.0 / API 26）。
 * API 23（KaihongOS）没有 UIDesignKit：改为普通 Row 容器 + 系统磨砂（COMPONENT_ULTRA_THIN）
 * + 半透明底色，保留原参数签名以兼容所有调用方。
 */
@Component
export struct HdsMiniBarButton {
  /** 按钮栏宽度 */
  @Prop barWidth: number = 50;
  /** 按钮栏高度 */
  @Prop barHeight: number = 50;
  /** 容器内边距 */
  @Prop contentPadding: number = 8;
  /** 容器尺寸，优先使用此值，未设置时自动计算 */
  @Prop containerSize: SizeOptions | undefined = undefined;
  /** 图标资源（SymbolGlyph 资源类型） */
  @Prop iconResource: Resource = $r('sys.symbol.plus');
  /** 图标大小 */
  @Prop iconSize: number = 27;
  /** 图标颜色数组 */
  @Prop iconColor: ResourceColor[] = [Color.Gray];
  /** 遮罩颜色（保留参数，API 23 无系统材质遮罩） */
  @Prop maskColor: ResourceColor = Color.Transparent;
  /** 按钮栏底部边距（保留参数） */
  @Prop barBottomMargin: number = 8;
  /** 按钮栏位置（保留参数） */
  @Prop barPosition: BarPosition = BarPosition.End;
  /** 按钮栏是否与内容重叠（保留参数） */
  @Prop barOverlap: boolean = true;
  /**
   * 按钮点击事件回调。
   * ⚠️ 不能写成 @Prop：ArkTS 的 @Prop 不支持函数类型，传入回调时运行时会抛
   *    BusinessError 140115（attempt to assign value type: 'function'）直接闪退
   *    （消息中心进入时 WhisperInputBar / WhisperPage 都传了 onButtonClick）。
   *    普通成员在构造时赋值即可，本组件内部也不需要在回调变化时重建。
   */
  onButtonClick: () => void = () => {};
  @StorageLink('isDarkMode') isDarkMode: boolean = false;

  @Builder
  defaultButtonBuilder() {
    SymbolGlyph(this.iconResource)
      .fontSize(this.iconSize)
      .fontColor(this.iconColor)
  }

  @BuilderParam buttonContent: () => void = this.defaultButtonBuilder;

  private getComputedContainerSize(): SizeOptions {
    if (this.containerSize !== undefined) {
      return this.containerSize;
    }
    return {
      width: this.barWidth + this.contentPadding * 4,
      height: this.barHeight + this.contentPadding * 4
    };
  }

  private surfaceColor(): ResourceColor {
    return GlassMaterial.fallbackColor('control', this.isDarkMode);
  }

  build() {
    Row() {
      Row() {
        this.buttonContent()
      }
      .width(this.barWidth)
      .height(this.barHeight)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .borderRadius(Math.min(this.barWidth, this.barHeight) / 2)
      .backgroundColor(this.surfaceColor())
      .backgroundBlurStyle(GlassMaterial.fallbackBlur('control'))
      .clip(true)
      .onClick(() => {
        this.onButtonClick();
      })
    }
    .size(this.getComputedContainerSize())
    .padding(this.contentPadding)
    .justifyContent(FlexAlign.Center)
  }
}
