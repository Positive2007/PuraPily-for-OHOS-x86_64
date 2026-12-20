/**
 * Match the settings page's native anchored dropdown across video and live playback.
 * API 23 没有 MenuOptions.systemMaterial / uiMaterial：去掉材质字段，只保留位置与圆角。
 */
export function playbackMenuOptions(_dark: boolean, onDisappear: () => void): MenuOptions {
  return {
    placement: Placement.BottomRight, enableArrow: false, borderRadius: 24, onDisappear: onDisappear
  };
}

/** Native interaction material for sliders and switches: API 23 无材质，返回 undefined（调用点已移除挂载）。 */
export function playbackControlMaterial(_dark: boolean): Object | undefined {
  return undefined;
}
