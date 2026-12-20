import { SPLIT_HANDLE_HEIGHT, SPLIT_HANDLE_WIDTH, splitHandleX } from '../utils/SplitPaneGeometry';

/**
 * Controlled split layout. The caller owns the ratio and release animation.
 * Slots stay mounted as bounds change. Omit primary bounds for a layer using window coordinates.
 */
@Component
export struct SplitPaneLayout {
  @BuilderParam primary: () => void;
  @BuilderParam secondary: () => void;
  @Prop primaryWidth: Length = '100%';
  @Prop primaryHeight: Length = '100%';
  @Prop primaryX: number = 0;
  @Prop primaryY: number = 0;
  @Prop secondaryWidth: number = 1;
  @Prop secondaryHeight: number = 1;
  @Prop secondaryX: number = 0;
  @Prop secondaryY: number = 0;
  @Prop showHandle: boolean = true;
  @Prop swapped: boolean = false;
  /**
   * 退全屏到分栏期间，把整个副栏（含分发线）沿副栏方向推出窗口的距离。
   *
   * 全屏态下副栏本来就被全屏底板盖住、停在静止位置；退出时若直接撤底板，
   * 副栏会「原地啪一下出现」，视频再单独缩 200ms —— 两件事各走各的。
   * 这里由调用方按同一条插值进度把它推回窗口外再滑回来，
   * 于是「视频缩小」和「分栏推入」是同一个动作。其余时刻恒 0。
   */
  @Prop secondaryShiftX: number = 0;
  /** 分发线透明度：滑入起点它还在窗口边缘外，先淡出避免边缘闪一条。 */
  @Prop handleOpacity: number = 1;
  @Prop dividerTop: number = 0;
  @Prop dividerHeight: number = 0;
  @Prop handleWidth: number = SPLIT_HANDLE_WIDTH;
  @Prop handleHeight: number = SPLIT_HANDLE_HEIGHT;
  @Prop handleId: string = '';
  @Prop handleLabel: string = '拖动调节分栏大小';
  /** 副栏是否已收起（仅用于切换按钮图标/位置；实际滑出由调用方的 expand 进度驱动）。 */
  @Prop @Watch('onPanelCollapsedChanged') panelCollapsed: boolean = false;
  @Prop showToggle: boolean = false;
  @Prop windowWidth: number = 0;
  @Prop toggleId: string = 'reference-landscape-panel-toggle';
  @Prop toggleLabel: string = '收起侧栏';
  @Prop expandLabel: string = '展开侧栏';
  /** 侧栏收起后，鼠标悬停到窗口边缘热区才显示展开按钮。 */
  @State private edgeHovered: boolean = false;
  onTogglePanel: () => void = () => {};

  private onPanelCollapsedChanged(): void {
    this.edgeHovered = false;
  }
  onResizeStart: () => void = () => {};
  onResizeUpdate: (offset: number) => void = () => {};
  onResizeEnd: (offset: number, cancelled: boolean) => void = () => {};

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Stack({ alignContent: Alignment.TopStart }) {
        this.secondary()
      }.width(this.secondaryWidth).height(this.secondaryHeight)
        .position({ x: this.secondaryX + this.secondaryShiftX, y: this.secondaryY })
        .hitTestBehavior(HitTestMode.None)

      Stack({ alignContent: Alignment.TopStart }) {
        this.primary()
      }.width(this.primaryWidth).height(this.primaryHeight)
        .position({ x: this.primaryX, y: this.primaryY })
        .hitTestBehavior(HitTestMode.None)

      if (this.showHandle && !this.panelCollapsed) {
        Stack({ alignContent: Alignment.Center }) {
          Row().width(4).height(42).borderRadius(2).backgroundColor('#45494F')
            .translate({ x: this.swapped ? -2 : 2 })
          if (this.showToggle) {
            // 分发线中点的收起按钮：收起后播放器铺满窗口，进入非全屏沉浸观看。
            Stack({ alignContent: Alignment.Center }) {
              Text(this.swapped ? '‹' : '›')
                .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
                .translate({ y: -1 })
            }
            .width(26).height(26).borderRadius(13)
            .backgroundColor('#B3000000')
            .border({ width: 0.5, color: '#40FFFFFF' })
            // 整体挪进副栏一侧，只贴分隔线、不压到播放器画面（播放区在左→右移；播放区在右→左移）。
            .translate({ x: this.swapped ? -13 : 13 })
            .id(this.toggleId)
            .accessibilityText(this.toggleLabel)
            .onClick(() => this.onTogglePanel())
          }
        }.width(this.handleWidth).height(this.handleHeight)
          .id(this.handleId)
          .accessibilityText(this.handleLabel)
          .position({ x: splitHandleX(this.secondaryX + this.secondaryShiftX, this.secondaryWidth, this.swapped, this.handleWidth),
            y: this.dividerTop + (this.dividerHeight - this.handleHeight) / 2 })
          .opacity(this.handleOpacity)
          .gesture(PanGesture({ direction: PanDirection.Horizontal, distance: 1 })
            .onActionStart(() => this.onResizeStart())
            .onActionUpdate((event: GestureEvent) => this.onResizeUpdate(event.offsetX))
            .onActionEnd((event: GestureEvent) => this.onResizeEnd(event.offsetX, false))
            .onActionCancel(() => this.onResizeEnd(0, true)))
      }
      if (this.showToggle && this.panelCollapsed) {
        // 侧栏收起后，展开按钮默认隐藏；鼠标移到窗口边缘热区才浮现（播放区在左→右缘 ‹；播放区在右→左缘 ›）。
        // 热区本身可点击，触屏设备直接点边缘也能展开。
        Stack({ alignContent: Alignment.Center }) {
          Stack({ alignContent: Alignment.Center }) {
            Text(this.swapped ? '›' : '‹')
              .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
              .translate({ y: -1 })
          }
          .width(26).height(56).borderRadius(13)
          .backgroundColor('#99000000')
          .border({ width: 0.5, color: '#40FFFFFF' })
          .opacity(this.edgeHovered ? 1 : 0)
          .animation({ duration: 150, curve: Curve.EaseOut })
          .id(this.toggleId)
          .accessibilityText(this.expandLabel)
        }
        .width(34).height(160)
        .position({
          x: this.swapped ? 0 : Math.max(0, this.windowWidth - 34),
          y: this.dividerTop + (this.dividerHeight - 160) / 2
        })
        .onHover((isHover: boolean) => { this.edgeHovered = isHover; })
        .onClick(() => this.onTogglePanel())
      }
    }.width('100%').height('100%').hitTestBehavior(HitTestMode.None)
  }
}
