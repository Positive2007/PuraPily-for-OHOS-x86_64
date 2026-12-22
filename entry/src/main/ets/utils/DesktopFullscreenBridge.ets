/**
 * 桌面窗口真全屏桥：EntryAbility 在 loadContent 回调里用 windowStage 的主窗口注册
 * 进入/退出全屏的严格链式实现；播放页只负责按需请求，不直接持有窗口做窗口级全屏切换。
 *
 * 开鸿 x86 PC（deviceType=default）实测唯一生效的组合：
 *   1) setWindowLayoutFullScreen(true)  — 布局铺到系统栏下方
 *   2) setWindowSystemBarEnable([])     — 压住底部任务栏
 *   3) setWindowDecorVisible(false)     — 隐藏标题栏（必须最后调：前两步会重建 decor）
 */
export type DesktopFullscreenAction = () => Promise<void>;

let enterAction: DesktopFullscreenAction | null = null;
let exitAction: DesktopFullscreenAction | null = null;

export function registerDesktopFullscreen(enter: DesktopFullscreenAction, exit: DesktopFullscreenAction): void {
  enterAction = enter;
  exitAction = exit;
}

export function hasDesktopFullscreenHandler(): boolean {
  return enterAction !== null && exitAction !== null;
}

/** 请求进入（enter=true）或退出桌面真全屏；返回是否已执行。 */
export async function requestDesktopFullscreen(enter: boolean): Promise<boolean> {
  const action: DesktopFullscreenAction | null = enter ? enterAction : exitAction;
  if (!action) return false;
  try {
    await action();
    return true;
  } catch (_e) {
    return false;
  }
}
