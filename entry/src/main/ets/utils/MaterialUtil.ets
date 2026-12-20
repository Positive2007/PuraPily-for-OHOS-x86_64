import { logInfo } from './Logger';

/**
 * 沉浸光感（ImmersiveMaterial）能力判断 + 材质对象工厂。
 *
 * API 23（KaihongOS）没有 @kit.ArkUI 的 uiMaterial / @kit.UIDesignKit 的 hdsMaterial：
 * available() 恒为 false，sheetMaterial()/pillMaterial()/emoteMaterial() 恒返回 undefined，
 * 所有弹窗、半模态面板、表情面板自动走各自原有的不透明底色降级配方。
 */
export class MaterialUtil {
  /** API 23 无沉浸光感材质，恒按不支持处理。 */
  static available(): boolean {
    return false;
  }

  /** 给 bindSheet 用的沉浸光感材质：API 23 恒返回 undefined（走降级底色）。 */
  static sheetMaterial(): Object | undefined {
    logInfo('[MaterialUtil] API 23 无沉浸光感材质，半模态面板走降级底色');
    return undefined;
  }

  /** 提示胶囊专用材质：API 23 恒返回 undefined。 */
  static pillMaterial(): Object | undefined {
    return undefined;
  }

  /** 表情面板弹层专用材质：API 23 恒返回 undefined。 */
  static emoteMaterial(): Object | undefined {
    return undefined;
  }
}
