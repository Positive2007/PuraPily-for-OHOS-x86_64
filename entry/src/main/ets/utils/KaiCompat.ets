import { deviceInfo } from '@kit.BasicServicesKit';

/**
 * KaihongOS / API 23 兼容层。
 *
 * 开鸿当前只有 API 23，API 26 才有的 uiMaterial / systemMaterial / hdsMaterial / ShareKit /
 * NearLinkKit / RemoteCommunicationKit / LazyColumnLayout 等接口在此统一降级或替换。
 */

/** 等价于 HarmonyOS 6.x 的 deviceInfo.apiAvailable：按 sdkApiVersion 判断。 */
export function apiAvailable(version: string | number): boolean {
  try {
    const current: number = deviceInfo.sdkApiVersion ?? 0;
    if (typeof version === 'number') return current >= version;
    const major: number = parseInt(version.split('.')[0], 10);
    return !isNaN(major) && current >= major;
  } catch (_) {
    return false;
  }
}

/**
 * API 26 组件复用池信息（IReusableInfo）的占位类型。
 * API 23 没有 getCustomComponentContext().getReusePool()，复用池回调不会触发。
 */
export interface KaiReusableInfo {
  maxCount: number;
  count: number;
}
