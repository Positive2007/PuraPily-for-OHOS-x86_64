import { ShellMaterial } from './ShellMaterial';
import { OriginalMaterialProbe } from './OriginalMaterialProbe';

/**
 * 控制中心外壳材质（API 23 降级版）。
 * 原实现依赖 API 26 的 uiMaterial.Material / ImmersiveMaterial / systemMaterial；
 * API 23（KaihongOS）没有这些接口，统一走 ShellMaterial（半透明底 + backgroundEffect 模糊）。
 */
export class ImmersiveShellMaterial implements AttributeModifier<CommonAttribute> {
  private enabled: boolean;
  private style: number;
  private light: boolean;
  private captureMode: boolean;
  private fallback: boolean;

  constructor(enabled: boolean, style: number, light: boolean, captureMode: boolean, fallback: boolean = true) {
    this.enabled = enabled;
    this.style = style;
    this.light = light;
    this.captureMode = captureMode;
    this.fallback = fallback;
  }

  applyNormalAttribute(instance: CommonAttribute): void {
    OriginalMaterialProbe.inspect(instance);
    if (this.fallback) {
      new ShellMaterial(this.captureMode).applyNormalAttribute(instance);
    } else {
      instance.backgroundColor(Color.Transparent).backgroundEffect(undefined);
    }
  }
}
