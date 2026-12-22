import deviceInfo from '@ohos.deviceInfo';
import window from '@ohos.window';
import hilog from '@ohos.hilog';

const DOMAIN: number = 0x0000;
const TAG: string = 'PcDevice';

/** 设备类型本身就是桌面形态：2in1 / pc。 */
function deviceTypeIsDesktop(): boolean {
  const type: string = (deviceInfo.deviceType || '').toLowerCase();
  return type === '2in1' || type === 'pc';
}

let desktopCached: boolean = false;
let probeWindow: window.Window | undefined = undefined;
let lastProbeAt: number = 0;

/**
 * 开鸿 x86 PC 的 deviceType 上报为 default（不是 2in1/pc），只能看窗口形态：
 * 带系统标题栏装饰（getWindowDecorHeight > 0），或处于浮动 / 最大化 / 分屏这类自由窗口状态。
 * 手机 / 平板上窗口恒为 FULL_SCREEN 且装饰高度为 0，不会误判。
 */
function windowLooksDesktop(win: window.Window): boolean {
  try {
    const st: window.WindowStatusType = win.getWindowStatus();
    if (st === window.WindowStatusType.FLOATING || st === window.WindowStatusType.MAXIMIZE ||
      st === window.WindowStatusType.SPLIT_SCREEN) {
      return true;
    }
  } catch (_e) {}
  try {
    if (win.getWindowDecorHeight() > 0) return true;
  } catch (_e) {}
  return false;
}

/**
 * 注册主窗口用于桌面形态探测；必须在任何页面加载之前、拿到主窗口后立即调用一次。
 * 返回值即当前判定结果。
 */
export function registerDesktopProbeWindow(win: window.Window): boolean {
  probeWindow = win;
  const detected: boolean = refreshDesktopWindow(true);
  try {
    let st: number = -1;
    let decor: number = -1;
    try { st = win.getWindowStatus(); } catch (_e) {}
    try { decor = win.getWindowDecorHeight(); } catch (_e) {}
    hilog.info(DOMAIN, TAG, 'probe: deviceType=%{public}s status=%{public}d decor=%{public}d desktop=%{public}s',
      deviceInfo.deviceType, st, decor, String(detected));
  } catch (_e) {}
  return detected;
}

/**
 * 重新探测一次窗口形态。命中后永久缓存为 true（最小化等瞬时状态不会把它翻回 false）。
 * force 为 true 时忽略节流，用于启动后补测一次。
 */
export function refreshDesktopWindow(force?: boolean): boolean {
  if (desktopCached) return true;
  if (deviceTypeIsDesktop()) {
    desktopCached = true;
    return true;
  }
  const win: window.Window | undefined = probeWindow;
  if (!win) return false;
  const now: number = Date.now();
  if (force !== true && now - lastProbeAt < 400) return false;
  lastProbeAt = now;
  if (windowLooksDesktop(win)) {
    desktopCached = true;
    try {
      hilog.info(DOMAIN, TAG, 'desktop window detected: deviceType=%{public}s status=%{public}d decor=%{public}d',
        deviceInfo.deviceType, win.getWindowStatus(), win.getWindowDecorHeight());
    } catch (_e) {}
    return true;
  }
  return false;
}

/**
 * 是否为桌面窗口环境：2in1 / PC，或 deviceType=default 但运行在自由窗口形态的开鸿 PC。
 * 桌面窗口由系统管理标题栏与任务栏，不应进入移动端沉浸式全屏布局，也没有手机式状态栏/导航条。
 */
export function isPcLikeDevice(): boolean {
  if (desktopCached) return true;
  if (deviceTypeIsDesktop()) {
    desktopCached = true;
    return true;
  }
  return refreshDesktopWindow(false);
}

/**
 * 设备类型本身不是 2in1/pc，但窗口形态被探测为自由窗口（开鸿 x86 PC：deviceType=default）。
 * 这类设备的真全屏走 EntryAbility 主窗口上的严格三步链，而不是 2in1 的 maximize(沉浸式)。
 */
export function isWindowProbedDesktop(): boolean {
  return isPcLikeDevice() && !deviceTypeIsDesktop();
}
