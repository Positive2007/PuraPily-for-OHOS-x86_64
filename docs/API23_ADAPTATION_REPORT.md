# PuraPily 2.7.5 API 23（KaihongOS）适配报告

- 工程：本仓库（由上游 `aryue/PuraPily` 2.7.5 源码复制后适配，首个提交为上游 v2.7.5 原样导入）
- 编译：OpenHarmony API 23 SDK（6.1.0.32，SDK 目录下 `23/`），release 构建
- 产物：`PuraPily-<版本>-kaihong-api23-signed.hap` / `-unsigned.hap`（module.json：`minAPIVersion=23`、`targetAPIVersion=23`、`compileSdkVersion=6.1.0.32`，`deviceTypes=["default","tablet","2in1"]`；最新为 2.7.9）
- 验证：`unzip -t` 通过；API 26 x86_64 模拟器安装、启动、首页渲染、进入视频详情页均正常，无 jscrash（模拟器只能验证 JS/ArkUI 逻辑，不能验证开鸿模块缺失）

## 一、API 23 没有的接口 → 影响功能 → 处理方式

### 1. API 26 专属 ArkUI 材质 / 组件（开鸿 API 23 必然缺失）

| API 23 缺失项 | 影响的具体功能 | 删除 / 替换 |
|---|---|---|
| `@kit.ArkUI` 的 `uiMaterial`、`.systemMaterial(...)`、`ImmersiveStyle`（沉浸光感材质） | 顶栏/胶囊/菜单/输入胶囊/播放器提示弹层/半模态面板/卡片玻璃/控制中心/表情面板/分享面板等所有「玻璃」外观 | `utils/GlassMaterial.ets`、`utils/MaterialUtil.ets`、`utils/PlaybackMenuStyle.ets` 重写：`supported()/available()` 恒 false，`create*()` 恒返回 null；所有 `.systemMaterial(...)` 删除，统一降级为 `backgroundBlurStyle` + 半透明底色。涉及 `NativeCardGlass`、`NativeGlassSurface`、`NativeHeaderGlass`、`NativeGlassCapsule`、`NativeComposerSurface`、`CommentMenuSurface`、`DynamicBackToTopButton`、`ImmersiveLightWrapper`、`ImmersiveShellMaterial`、`HistoryHeaderBlur`、`CommentInputBar`、`EmoteManager`、`ReferenceDanmakuSettings`、`VideoControls`、`WhisperInputBar`、`FloatingBottomBar`、`PlayerLevelBar`、`OfflineCachePage` 等 |
| `MenuOptions.systemMaterial`、`CustomPopupOptions.colorMode/systemMaterial`、`AnchoredColorMode`、`SheetOptions.systemMaterial`、`openCustomDialog` 的 `LevelMode/ImmersiveMode` | 菜单、表情弹层、评论/回复半模态面板、播放器设置面板的材质与锚定配色 | 删除这些选项；菜单/弹层改用 `backgroundBlurStyle` + 底色 |
| `TabsAttribute.barFloatingStyle` | 底部悬浮导航条的悬浮胶囊布局 | 删除该调用，改由 `barModifier` 提供圆角 + 磨砂 + 底色 |
| `LazyColumnLayout`（API 26 懒加载纵向布局） | 搜索页、直播页长列表懒加载 | 替换为 `Column`（内容全量渲染，功能保留，长列表性能下降） |
| `LazyVWaterFlowLayout` / `LazyVGridLayout`（API 26 懒加载网格/瀑布流） | 搜索页结果瀑布流、直播页直播间网格 | 替换为 `Flex({ wrap: FlexWrap.Wrap })` + 百分比列宽（`LazyForEach` 保留；不再是真瀑布流，同排等高对齐，性能下降） |
| `IReusableInfo`、`UIUtils.getCustomComponentContext`、`@Component({ reusePool, poolAccepts })`（API 26 组件复用池） | 首页推荐/番剧频道/直播卡片刷新后的组件复用优化 | 删除 `reusePool/poolAccepts` 与 `UIUtils...getReusePool()`；新增 `utils/KaiCompat.ets` 的 `KaiReusableInfo` 占位类型；`HomeRefreshReusePools` 保留但不再注册复用池，复用回调不触发（仅性能影响） |
| `deviceInfo.apiAvailable` | 版本判断 | 改为 `KaiCompat.apiAvailable()`（基于 `deviceInfo.sdkApiVersion`） |
| `uiEffect.Filter.hdrBrightnessRatio` + `ohos.permission.HDR_BRIGHTNESS` 权限（API 23 未预定义，PreBuild 报 00303221） | HDR 视频播放时 UI 控件提亮、控制中心粒子 HDR 提亮 | 删除该权限声明；`utils/PlaybackHdrUi.ets` 的 `playbackHdrUiFilter()` 恒返回 undefined（控件保持原亮度）；`FirmwareParticles` 不再调用 `hdrBrightnessRatio` |

### 2. HMS 专属 Kit（OpenHarmony API 23 SDK 中不存在）

| API 23 缺失项 | 影响的具体功能 | 删除 / 替换 |
|---|---|---|
| `@kit.UIDesignKit`（`HdsNavigation`、`HdsTabs`、`hdsMaterial`、`hdsEffect`、`TitleBarStyleOptions`、`gradientTitleBarStyle`） | 各页渐变模糊标题栏、搜索/历史页搜索框、弹幕输入胶囊、悬浮按钮材质、点光源追光、动态页 UP 面板、沉浸式探测 | `HdsNavigation` → `Stack` + 磨砂顶栏覆盖层（`WhisperChatView`、`DynamicDetailPage`）；`HdsTabs` → `Row`/`Column` 磨砂壳（`SearchPage`、`WatchHistoryPage`）；`HdsMiniBarButton` 重写为 `Row` + 磨砂按钮；`hdsEffect` 点光源/追光删除；`HeaderStyle.gradientTitleBarStyle()` 返回空对象；`ParticleMaterial` 固定返回 0.6；`FavoritesPage` 沉浸式恒 false；`DynamicsPage/Index` 的 `uiMaterial.ImmersiveStyle` 改为字符串 |
| `@kit.ShareKit`（`systemShare`） | 评论/视频/直播/图片分享面板；从系统分享接收文本/链接 | 删除分享面板与 `shareController`；视频/直播/评论分享改为剪贴板「复制链接」+ toast；图片操作只保留保存到相册（`PreviewImageActions` 删除「分享图片」，`PreviewImageFile.share` 返回 false）；`EntryAbility.sharedLink()` 改为只解析 `want.uri` 与 `want.parameters` 字符串（B 站链接/BV/av 号） |
| `@kit.NearLinkKit`（星闪设备管理） | 音频输出实验页星闪耳机读取/对照、播放音频路由里星闪设备名称 | 删除星闪设备读取与对照实现：`PlaybackAudioOutput` 恒无星闪名称，`AudioOutputLab.readNearLink()/matchNearLink()` 返回提示文案，`requestNearLinkPermission()` 不再申请权限；删除 `module.json5` 的 `ACCESS_NEARLINK` 权限 |
| `@kit.RemoteCommunicationKit`（`rcp`） | b23.tv 短链解析 | 改用 `@kit.NetworkKit` 的 `http.createHttp()` 请求并读取 `location` 头 |
| `@hms.hds.hdsMaterial`（旧包名） | 材质查询 | 已随 `UIDesignKit` 一起删除 |

### 3. API 23 SDK 有声明但 API 版本更高的接口（编译期全部暴露）

| API 23 缺失项 | 影响的具体功能 | 删除 / 替换 |
|---|---|---|
| `@kit.AbilityKit` 的 `systemConfiguration.onSystemConfigurationUpdated`（API 24） | 运行中跟随系统字号变化实时调整 | 删除监听，`AppScaleService.watchSystemFontScale()` 只记录日志并跳过（仅启动/切换时对齐一次字号） |
| `AudioRoutingManager.declareDeviceTypesCompatibility`（API 26） | 向系统声明星闪音频路由类型兼容 | 删除调用，实验页显示「API 23 不支持」提示 |
| `AudioDeviceType.NEARLINK` 之外相关路由处理 | 星闪耳机图标/名称 | `PlaybackAudioOutput.selectedNearLinkName()` 恒返回空串 |

## 二、模块清点

- 编译期已不再引用任何 API 23 SDK 中不存在的 Kit / 符号；`grep` 全工程无 `uiMaterial/hdsMaterial/HdsTabs/HdsNavigation/UIDesignKit/ShareKit/NearLinkKit/RemoteCommunicationKit/systemMaterial/IReusableInfo/LazyColumnLayout/LazyVWaterFlowLayout/barFloatingStyle/AnchoredColorMode/reusePool/poolAccepts/@hms.*` 残留（除注释）。
- 编译后 TS 回归检查（ets-loader 组件创建规则）：0 处直接 `Xxx({...})` 调用，无「class constructor cannot be called without new」类闪退风险。
- 仍保留且 API 23 SDK 声明存在的模块：`@kit.ArkUI`、`AbilityKit`、`NetworkKit`、`BasicServicesKit`、`ArkData`(仅 `preferences`，开鸿已验证)、`MediaKit`、`ImageKit`、`PerformanceAnalysisKit`(hilog)、`CoreFileKit`、`ArkTS`、`AudioKit`、`MultimodalAwarenessKit`(motion，智能握持导航条)、`MediaLibraryKit`、`ConnectivityKit`(蓝牙 A2DP / wifiManager)、`LocalizationKit`(i18n / resourceManager)、`ArkWeb`(登录 WebView)、`FormKit`(桌面卡片)、`NotificationKit`/`BackgroundTasksKit`(离线缓存传输)、`SensorServiceKit`(全屏方向)、`IPCKit`、`AssetStoreKit`、`CryptoArchitectureKit`、`@ohos.resourceschedule.backgroundTaskManager`、`@ohos.wantAgent`、`@ohos.PiPWindow`、`@ohos.graphics.displaySync`、`@ohos.multimedia.avsession` 等。
  - 其中 `MediaKit`(AVPlayer)、`ArkWeb`、`FormKit`、`NotificationKit`、`SensorServiceKit`、`IPCKit`、`MultimodalAwarenessKit` 在开鸿真机上尚未实测；若真机启动日志显示某模块缺失，可在启动链做动态导入或降级（但会分别影响视频播放、登录、桌面卡片、离线通知、全屏方向、智能握持等核心功能，故本次未删除）。

## 三、行为变化摘要（用户可感知）

1. 所有玻璃/光感材质改为系统磨砂 + 半透明底色（外观变朴素，功能不变）。
2. 分享面板全部移除：视频/直播/评论改为「复制链接」，图片只能保存到相册；不再接收系统分享面板传来的内容（仍支持点链接/打开方式启动）。
3. 星闪（NearLink）耳机信息与对照实验不可用；蓝牙部分保留。
4. HDR 视频下界面不再额外提亮。
5. 搜索/直播长列表改为非懒加载 `Flex` 换行布局，卡片对齐与滚动性能下降。
6. 运行中系统字号变化不再实时跟随。
7. 系统分享/星闪相关权限 `ACCESS_NEARLINK` 已从清单删除。

## 四、v2.7.6 PC（2in1）真机问题修复

版本：`2.7.6` / `versionCode 2007006`（`PuraPily-2.7.6-kaihong-api23-{signed,unsigned}.hap`）。针对开鸿 API 23 PC 形态反馈的五个问题：

1. **悬浮底栏默认关闭**：`utils/ReferenceAppearance.ets` 读取偏好默认值 `true → false`；`Index/HomePage/DiscoverPage/DynamicsPage/LivePage/ProfilePage/MinimalHome` 的 `@StorageLink/@StorageProp('floatingBottomBar')` 初始值同步改为 `false`。设置-外观与交互-底栏与手势仍可手动开启。
2. **启动沉浸式全屏 / 底栏被任务栏遮挡**：新增 `utils/PcDevice.ets`（`isPcLikeDevice()` 判断 `deviceType` 为 `2in1`/`pc`）。PC 上：
   - `EntryAbility.setupImmersiveWindow()` 不再调用 `setWindowLayoutFullScreen(true)`，改为 `setWindowLayoutFullScreen(false)` 并尝试 `setWindowDecorVisible(true)`；启动即把 `statusBarHeight/realStatusBarHeight/navIndicatorHeight/realNavIndicatorHeight` 置 0；
   - `applyOrientationLockFromPrefs()`、`StatusBarUtils.updateStatusBarColor/setStatusBarHidden/setPlayerStatusBarContent/restoreThemeStatusBarContent/setSystemBars/statusBarInset/updateNavigationInset`、`PlaybackWindow` 的方向/系统栏调用、`ProfilePage` 旋转设置、`LivePlayerPage/OfflineInlinePlayer/VideoPlayerPage` 的 `setPreferredOrientation` 在 PC 上一律跳过（避免再次把窗口切进沉浸式或强制旋转）；
   - 首页 `statusBarHeight=0`、`navIndicatorHeight=0`，固定底栏不再被顶出/遮挡。
3. **播放页底部控件被裁切**：PC 窗口态 `getWindowProperties().windowRect` 含标题栏（实测窗口 2090×1394，`drawableRect={left:0,top:70,width:2090,height:1324}`）。`WindowViewport.refresh()`/`windowSizeChange`、`VideoPlayerPage.initW()/syncFullscreenWindowRect()` 在 PC 上改用 `drawableRect` 的宽高换算 vp，`cw/ch` 与页面真实可绘制区一致，底部进度条/按钮完整显示。
4. **播放器上方黑色未利用区域**：`VideoPlayerPage.referenceSafeTop()` 在 PC 上返回 0（原来回退 40vp 状态栏高度，导致 `SplitPaneLayout` 副栏与播放区整体下移、上方露出黑底）；`shrinkVideoTop/prepareFloatingGeometry/refreshSafeAreaLeft` 的 40vp 兜底同步改为 PC 为 0。视频在播放区内上下居中，不再出现上方明显偏大的黑条（日间/深色一致）。
5. **空格键 / 双击暂停播放 / ESC 退出全屏**：`VideoPlayerPage` 根 `Stack` 增加 `.focusable(true).defaultFocus(true).onKeyEventDispatch(handlePlayerKeyEvent)`；PC 键盘空格（`KeyCode.KEYCODE_SPACE`，`KeyType.Down`，180ms 去抖）触发 `togglePP()`，在评论/弹幕输入与各类弹层打开时不拦截；ESC（`KeyCode.KEYCODE_ESCAPE`，250ms 去抖）在全屏态复用 `onBackPress()` 逻辑退出全屏（先关弹层/解锁再退全屏）；双击播放区原有 `onTD` 250ms 双击检测保持可用。PC 全屏改为**真正窗口全屏**：`prepareFullscreenEnvironment()` 调 `maximize(ENTER_IMMERSIVE_DISABLE_TITLE_AND_DOCK_HOVER)`（回退 `ENTER_IMMERSIVE`），`restoreOrientationOnly()` 调 `recover()`（原为最大化则 `maximize(EXIT_IMMERSIVE)`），并等待 `drawableRect` 尺寸落到页面后再布局；不再只是应用内布局铺满。

模拟器验证（MateBook Pro，2in1，HarmonyOS 7.0.0 / API 26 x86_64，非开鸿 API 23）：覆盖安装启动正常，首页为固定底栏且完整可见；设置中「悬浮底栏」默认关闭；播放页底部控件完整显示、浅色/深色下播放器上方无异常黑条；`uitest keyEvent 2050` 空格可暂停/继续，`doubleClick` 可暂停/恢复；进入全屏后窗口铺满整个屏幕（无标题栏/任务栏），`uitest keyEvent 2070`（ESC）可恢复为原浮动窗口（带标题栏、任务栏与左右分栏布局）。

## 五、v2.7.7 非全屏沉浸观看（侧栏收起/展开）

版本：`2.7.7` / `versionCode 2007007`（`PuraPily-2.7.7-kaihong-api23-{signed,unsigned}.hap`）。

- 横屏分栏的分隔线手柄处新增圆形箭头按钮（`SplitPaneLayout`：`showToggle/panelCollapsed/onTogglePanel`，`VideoPlayerPage.toggleReferenceSidePanel()`）：
  - 点击后 260ms 动画把 `referenceLandscapeExpandProgress` 由 0 → 1，右侧简介/评论/相关视频面板滑出窗口，播放区铺满整个应用窗口；仍保留窗口标题栏/任务栏（不进入窗口全屏），播放区上方显示返回/顶栏、下方显示半屏控制栏，点击播放区可唤出控制栏，即此前「假全屏」的观感。
  - 收起后原分隔线按钮消失，窗口右缘（播放区在左时，chevron ‹）/左缘（播放区在右时，chevron ›）显示窄条展开按钮，点击动画恢复分栏。
  - 按钮仅在 `referenceLayout && isLs && !fs && !isAnimatingToFS && !isLightsOff` 时显示；进入全屏后保持收起状态，退出全屏回到收起布局；不影响原有拖动分隔线调节宽度（`PanGesture` 仍在外层手柄 Stack 上）。
- 构建：OpenHarmony API 23 SDK `BUILD SUCCESSFUL`（`build_api23_9.log`），ets-loader 组件直调扫描 0 处。
- MateBook Pro 2in1 模拟器验证：分隔线中点出现圆形 › 按钮；点击后右侧面板收起、视频铺满窗口且标题栏/任务栏保留；点击播放区显示顶栏与底部控制栏；点击右缘 ‹ 按钮恢复分栏。

## 六、v2.7.8 收起态展开按钮悬停显隐 & 收起按钮不遮挡视频

版本：`2.7.8` / `versionCode 2007008`（`PuraPily-2.7.8-kaihong-api23-{signed,unsigned}.hap`）。

- **收起态展开按钮默认隐藏，鼠标移到窗口边缘热区才显示**（`components/SplitPaneLayout.ets`）：
  - 新增 `@State edgeHovered`、`@Prop windowWidth`、`@Prop expandLabel`，以及 `@Watch('onPanelCollapsedChanged')`（侧栏状态切换时重置 `edgeHovered = false`，避免残留悬停态）；
  - 收起态渲染一个 34×160vp 贴窗口边缘的透明热区（`swapped ? x=0 : x=windowWidth-34`，垂直居中于分隔线区段），`.onHover(isHover => edgeHovered = isHover)`，`.onClick(() => onTogglePanel())`（触屏设备直接点边缘热区同样可展开）；
  - 热区内的 26×56vp 圆角竖条按钮 `.opacity(edgeHovered ? 1 : 0)` + 150ms `EaseOut` 过渡；鼠标移出热区后按钮淡出消失，不遮挡视频画面。
- **未收起时的收起按钮不再压住视频画面**：分隔线手柄中点的 26×26vp 圆形按钮通过 `.translate({ x: swapped ? -13 : 13 })` 整体挪进侧栏一侧，左缘正好贴分隔线、完全落在简介面板内（`uitest dumpLayout` 实测：分隔线手柄 `[2004,1071][2065,1208]`，按钮 `[2035,1115][2084,1164]`，按钮左缘 = 分隔线 x，与视频区零重叠）；`translate` 同时移动命中区域，点击仍可正常收起/展开。
- 构建：OpenHarmony API 23 SDK `BUILD SUCCESSFUL`（`build_api23_11.log`），ets-loader 组件直调扫描 0 处。
- MateBook Pro 2in1 模拟器验证：展开态圆形 › 按钮位于侧栏左缘（不再压视频）；点击收起后右缘无按钮；`uinput -M -m` 将鼠标移到右缘热区后出现 ‹ 按钮；移回视频区后按钮消失；点击热区恢复分栏且按钮回到侧栏左缘。

## 七、v2.7.9 开鸿真机（deviceType=default）桌面窗口识别、真全屏与启动不最大化

版本：`2.7.9` / `versionCode 2007009`（`PuraPily-2.7.9-kaihong-api23-{signed,unsigned}.hap`）。

**问题根因**：开鸿 x86 PC 的 `deviceInfo.deviceType` 上报为 `default`（不是 `2in1`/`pc`），此前 `isPcLikeDevice()` 判为 false，导致：
1. 启动走移动端分支 `setWindowLayoutFullScreen(true)`——开鸿 x86 上该接口会把窗口钉成不可缩放的「最大化」形态（标题栏与系统状态栏叠在一起、拖拽/还原异常），即「启动默认最大化」；
2. 播放页全屏走移动端旋转分支（`setPreferredOrientation` + 布局全屏），窗口不会真正全屏，标题栏与任务栏仍在，只是内容铺满窗口。

**改动**：

- `utils/PcDevice.ets`：新增运行时窗口形态探测。`registerDesktopProbeWindow(win)` 在 `onWindowStageCreate` 里注册主窗口；`windowLooksDesktop()` 判定条件为 `getWindowStatus()` 为 `FLOATING`/`MAXIMIZE`/`SPLIT_SCREEN`，或 `getWindowDecorHeight() > 0`（手机/平板恒为 `FULL_SCREEN` 且装饰高度 0，不会误判）；命中后永久缓存为 true；`isPcLikeDevice()` 在 deviceType 非 2in1/pc 时回退到该探测。`refreshDesktopWindow(true)` 用于首帧后与进播放页前补测。
- `entryability/EntryAbility.ets`：新增 `normalizeDesktopWindow(win)`（桌面窗口启动规范化）：`setWindowLayoutFullScreen(false)` → `setWindowSystemBarEnable(['status','navigation'])` → `setTitleAndDockHoverShown(true, true)` → 若 `getWindowStatus()` 为 `MAXIMIZE`/`FULL_SCREEN` 则 `recover()` 还原为普通浮动窗口 → `setWindowDecorVisible(true)` → 状态栏/导航条安全高度置 0；`setupImmersiveWindow()` 桌面分支调用它；首帧后 500ms 补测若才识别为桌面窗口则再补做一次规范化。启动不再默认最大化，用户手动最大化得到的是标准最大化窗口。
- `pages/VideoPlayerPage.ets`：`isPcDevice` 改为可变字段，`aboutToAppear` 里 `refreshDesktopWindow(true)` 后重新取值；桌面窗口真全屏改为「严格链序」（与开鸿 x86 实测结论一致）：
  - 进入：`getWindowStatus()` 为 `MAXIMIZE` 先 `recover()` → `maximize(ENTER_IMMERSIVE_DISABLE_TITLE_AND_DOCK_HOVER)`（回退 `ENTER_IMMERSIVE` / `maximize()`）→ `setWindowLayoutFullScreen(true)` → `setWindowSystemBarEnable([])` → `setSpecificSystemBarEnabled('status', false)` → `setTitleAndDockHoverShown(false, false)` → 最后 `setWindowDecorVisible(false)`（前几步会重建 decor，隐藏标题栏必须最后）；用 `pcFsEntered_` 记录是否由本页进入过全屏。
  - 退出：`setWindowLayoutFullScreen(false)` → `setWindowSystemBarEnable(['status','navigation'])` → `setSpecificSystemBarEnabled('status', true)` → `setTitleAndDockHoverShown(true, true)` → 无条件 `recover()` → 进入前为 `MAXIMIZE` 则 `maximize(EXIT_IMMERSIVE)` → 最后 `setWindowDecorVisible(true)`。
- 构建：OpenHarmony API 23 SDK `BUILD SUCCESSFUL`（`build_api23_15.log`），ets-loader 组件直调扫描 0 处。
- MateBook Pro 2in1 模拟器（API 26 x86_64）回归：启动浮窗 `[515,281][2605,1675]`（status=4 FLOATING）首页/底栏正常；播放页进入全屏后窗口 `[0,0][3120,2080]` 铺满屏幕、无标题栏/任务栏；ESC 退出后恢复原浮窗与左右分栏布局。
- 未验证：开鸿真机上的实际全屏链与启动窗口形态（模拟器为 API 26 2in1，无法复现 deviceType=default 的开鸿窗口管理器行为），需在开鸿真机复测。

## 八、v2.7.10 开鸿严格全屏链、消息中心闪退修复、PC 播放交互与音量/弹幕输入

版本：`2.7.10` / `versionCode 2007010`（`PuraPily-2.7.10-kaihong-api23-{signed,unsigned}.hap`）。

**1. 开鸿真全屏（严格链式）**

- 新增 `utils/DesktopFullscreenBridge.ets`：模块级 `enterAction` / `exitAction`，`registerDesktopFullscreen(enter, exit)`、`hasDesktopFullscreenHandler()`、`requestDesktopFullscreen(enter)`（try/catch，返回是否执行）。
- `entryability/EntryAbility.ets`：`loadContentWithScale` 的 `windowStage.loadContent('pages/Index', cb)` 回调内取 `windowStage.getMainWindowSync()` 并注册 `enterKaihongFullscreen(win)` / `exitKaihongFullscreen(win)`：
  - 进入：`desktopFullscreenActive = true` → `await win.setWindowLayoutFullScreen(true)` → `await win.setWindowSystemBarEnable([])` → `win.setWindowDecorVisible(false)`（**必须最后**，前两步会重建 decor，早调会被重置）；
  - 退出：`desktopFullscreenActive = false` → `setWindowLayoutFullScreen(false)` → `setWindowSystemBarEnable(['status','navigation'])` → `setWindowDecorVisible(true)`；
  - `normalizeDesktopWindow()` 开头 `if (this.desktopFullscreenActive) return;`，避免 `onForeground` 时把全屏还原。
- `utils/PcDevice.ets` 新增 `isWindowProbedDesktop()`（桌面窗口且非 2in1/pc，即开鸿 `deviceType=default`）；`VideoPlayerPage` 的 `enterPcFullscreenWindow()` / `exitPcFullscreenWindow()` 在该分支走桥（记录/恢复进入前窗口状态，退出后按需 `maximize()` / `recover()`），2in1/PC 仍走 v2.7.9 的 maximize 链。
- 该路径在 2in1 模拟器（API 26）不会执行，**需开鸿真机复测**。

**2. 「我的 → 消息中心」点击闪退**

- 根因：`components/infra/HdsMiniBarButton.ets` 的 `@Prop onButtonClick: (() => void) | undefined`——ArkTS 的 `@Prop` 不支持函数类型，`WhisperInputBar` 传入回调时运行时报 `BusinessError 140115 ... attempt to assign value type: 'function'`，进程崩溃（jscrash 栈：`WhisperInputBar.ts:918 → HdsMiniBarButton`）。
- 修复：改为普通成员 `onButtonClick: () => void = () => {};`，`.onClick(() => { this.onButtonClick(); })`（不传回调的调用方使用默认空函数）。
- 验证：重装后进入消息中心正常显示双栏「消息」页（未登录/无网络时为“加载失败/请先登录”提示，属正常），无新 jscrash。

**3. PC 视频播放操作逻辑（对齐网页端习惯）**

- 鼠标移动唤起 / 重置控制栏：`VideoPlayerPage` 根节点 `.onMouse((e) => this.onPcMouseMove(e))`，仅 `isPcDevice && e.action === MouseAction.Move` 生效；控制栏已显示时调用 `resetCT()` 续时，未显示时 `showCR()`；弹幕/字幕/评论面板、倍速/画质等弹层打开、切换全屏动画中、锁屏/关灯时不触发。
- 单击 = 暂停 / 播放：`onTU` 中 PC 单击改为延迟 250ms 调用 `togglePP()`（用于与双击区分），不再切换控制栏显隐。
- 双击 = 进入 / 退出全屏：`onTD` 中 PC 不再执行暂停/播放；`onTU` 中 PC 双击（`dtp_` 且未移动/未长按）直接 `toggleFS()` 并清空双击状态。
- 移动端分支保持原逻辑（单击显隐控制栏、双击暂停/播放）。

**4. 控制栏音量调节**

- `components/VideoControls.ets` 新增 `@Link volume`、`onVolumeChange`、`@Prop pcMode` 与 `@Builder VolumeControl()`：静音按钮（`volume-mute-toggle`，`isMuted || volume <= 0.001 ? ic_public_sound_off : ic_public_volume_down`）+ `Slider`（`volume-slider`，0~1、step 0.01、`SliderChangeMode.Begin/Moving/End/Click` 触发 `onVolumeChange`）。
- 横屏 / 全屏底栏（`ReferenceLandscapeBottomControls`）始终显示；竖屏半屏（`ReferenceHalfScreenControls`）在 `pcMode` 时显示。
- `VideoPlayerPage.setVolumeFromControlBar(v)`：clamp 0~1；`v > 0.001` 则 `vol = v, mute = false`，否则 `mute = true`（保留 `vol`）；设置 `video/audio.setVolume(1.0)` 并 `setSystemVolume(mute ? 0 : v)`；同步 `AppStorage globalVolume/globalMuted`。

**5. 关闭弹幕时隐藏输入栏**

- 横屏 / 全屏底栏：`if (this.isDanmakuEnabled) { NativeGlassInput('发个友善的弹幕见证当下', id landscape-danmaku-send) } else { Row().layoutWeight(1) }`；
- 连刷浮层（ReferenceChrome）：`Rect()` 分隔线与「发弹幕」胶囊（`feed-danmaku-input`）包在 `if (this.isDanmakuEnabled)` 内。

**验证（MateBook Pro 2in1 模拟器，API 26 x86_64，v2.7.10）**

- 构建：OpenHarmony API 23 SDK `BUILD SUCCESSFUL`（`build_api23_16.log`，仅有原有重复 id WARN）。
- 消息中心不闪退；播放页：隐藏状态下 `uinput -M -m` 移动鼠标控制栏出现；PC 单击暂停（按钮变播放三角、时间停住），再点恢复；`uinput -M -b` 双击进入全屏（铺满 3120×2080、无标题栏/任务栏），ESC 退出恢复浮窗分栏；全屏下鼠标移动唤起底栏。
- 音量：`uitest click` 静音按钮 → 空心喇叭 + 滑块归零；`uitest drag` 滑块 0→约 0.9 → 实心喇叭 + 滑块跟随；全屏下静音按钮同样生效。
- 弹幕：关闭后 `uitest dumpLayout` 中无 `landscape-danmaku-send`，重新开启后出现。
- 说明：模拟器以 `-noWindow` 启动，`uinput -M` 的鼠标按键注入（`-d/-u/-c`）无效（`Mouse is invisible`），按钮点击/拖动验证改用 `uitest uiInput click/drag`（触摸注入，触发同一套 `onClick` / `Slider` 逻辑）；真实鼠标单击/双击/悬停与开鸿严格全屏链需在开鸿真机复测。
