# 更新说明（本分支）

## v2.7.10（versionCode 2007010）

- 修复「我的 → 消息中心」一点击就闪退（`HdsMiniBarButton` 的 `@Prop onButtonClick` 函数类型不合法，改为普通成员）。
- 开鸿真全屏改为严格链式：在 `EntryAbility` 的 `loadContent` 回调内对主窗口依次 `setWindowLayoutFullScreen(true)` → `setWindowSystemBarEnable([])` → 最后 `setWindowDecorVisible(false)`；退出逆序恢复。
- 视频播放操作改为 PC 网页端习惯：鼠标移动唤起/重置控制栏、单击暂停/播放、双击进入/退出全屏（移动端逻辑不变）。
- 控制栏新增音量调节（静音按钮 + 0~1 滑块），横屏/全屏底栏与竖屏半屏（PC）均显示。
- 关闭弹幕时隐藏弹幕输入栏（横屏/全屏底栏与连刷浮层胶囊）。

## v2.7.9（versionCode 2007009）

- 开鸿 x86 PC（deviceType 为 default）按窗口形态识别为桌面窗口，启动不再默认最大化（recover 回普通浮窗）。
- 桌面窗口视频全屏改为严格链序（maximize 沉浸式 → 布局全屏 → 隐藏系统栏/任务栏 → 隐藏标题栏），退出全屏逆序恢复。

## v2.7.8（versionCode 2007008）

- 横屏播放页侧栏收起后，展开按钮默认隐藏，鼠标移到窗口边缘热区才显示，移开即消失。
- 未收起时，分隔线中点的收起按钮挪入侧栏一侧，不再压住视频画面。

## v2.7.7（versionCode 2007007）

- 横屏分栏分隔线新增圆形按钮：可收起/展开右侧简介、评论、相关视频面板，实现非全屏沉浸观看。

## v2.7.6（versionCode 2007006）

- PC（2in1）：「悬浮底栏」默认关闭。
- PC：修复启动即沉浸式全屏导致顶栏收起、底栏被任务栏遮挡。
- PC：修复播放页底部控件被裁切、播放器上方出现未利用黑条。
- PC：播放页支持空格键与双击暂停/继续；全屏改为真正的窗口全屏，ESC 退出全屏。

## v2.7.5-kaihong（versionCode 2007005）

- 首个基于 OpenHarmony API 23 SDK 编译的版本，可在开鸿（KaihongOS）x86_64 上安装运行。
- 移除/降级 API 23 缺失的 API 与 HMS 专属 Kit，详见 docs/API23_ADAPTATION_REPORT.md。
