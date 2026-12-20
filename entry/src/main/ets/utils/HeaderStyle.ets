// Finish the native gradient inside the title instead of extending over body content.
export const HEADER_GRADIENT_EXTRA_HEIGHT: number = 0;

/**
 * API 23（KaihongOS）没有 @kit.UIDesignKit 的 HdsNavigation / TitleBarStyleOptions /
 * ScrollEffectType：渐变模糊标题栏样式已不再需要，页面改用普通 Stack 顶栏 + 背景模糊。
 * 保留此导出避免调用方编译失败（已无实际作用）。
 */
export function gradientTitleBarStyle(_dark: boolean): Object {
  return {};
}
