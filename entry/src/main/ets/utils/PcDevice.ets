import deviceInfo from '@ohos.deviceInfo';

/**
 * 是否为 PC / 2in1 形态（开鸿 PC、MateBook 等桌面设备）。
 * PC 上窗口由系统管理标题栏与任务栏，不应进入沉浸式全屏布局，也没有手机式状态栏/导航条。
 */
export function isPcLikeDevice(): boolean {
  const type: string = (deviceInfo.deviceType || '').toLowerCase();
  return type === '2in1' || type === 'pc';
}
