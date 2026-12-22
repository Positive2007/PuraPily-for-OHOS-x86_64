<div align="center">

<img src="AppScope/resources/base/media/app_icon_v5.png" width="112" alt="PuraPily 图标" />

# PuraPily for OHOS x86_64

使用 ArkTS / ArkUI 开发的哔哩哔哩第三方客户端 **PuraPily** 的 **OpenHarmony API 23 / 开鸿（KaihongOS）x86_64** 适配分支

基于上游 [aryue/PuraPily](https://github.com/aryue/PuraPily) v2.7.5 源码移植 · 遵循 GNU GPL v3

[上游项目](https://github.com/aryue/PuraPily) · [适配报告](docs/API23_ADAPTATION_REPORT.md) · [许可证](LICENSE)

</div>

---

## 这个仓库是什么

上游 PuraPily 面向 HarmonyOS（API 26 / HarmonyOS 7.0.0，arm64-v8a）。本仓库把它的源码适配到 **OpenHarmony API 23 SDK（6.1.0.32）**，使其可以：

- 用 **OpenHarmony API 23 SDK** 从源码编译（`compileSdkVersion / targetSdkVersion / compatibleSdkVersion = 23`，`runtimeOS = OpenHarmony`）；
- 在 **开鸿（KaihongOS）x86_64 PC（2in1）** 上安装运行，并针对 PC 形态修复窗口、布局、键鼠交互问题；
- 产物 `deviceTypes = ["default", "tablet", "2in1"]`，同时保留 `x86_64` 与 `arm64-v8a` 原生库。

适配过程中删除/降级了 API 23 上不存在或属于 HMS 专属的接口，完整清单（缺失接口 → 影响功能 → 替换方式）见 [docs/API23_ADAPTATION_REPORT.md](docs/API23_ADAPTATION_REPORT.md)。

## 当前版本

| 项目 | 值 |
| --- | --- |
| 应用版本 | **2.7.10**（`versionCode 2007010`） |
| 包名 | `com.pura.pili`（与上游一致） |
| 基线 | 上游 `aryue/PuraPily` v2.7.5（`versionCode 2007005`） |
| 编译 SDK | OpenHarmony API 23（6.1.0.32） |
| 目标平台 | 开鸿 / OpenHarmony x86_64（PC 2in1、平板、default） |
| 许可证 | GPL-3.0-only |

> 安装包在 [Releases](../../releases) 中提供：
> `PuraPily-2.7.10-kaihong-api23-signed.hap`（已用调试证书签名，可直接 `hdc install`）与 `-unsigned.hap`（需自行签名）。
> 由于包名与上游相同，本分支会**覆盖安装/替换**设备上已有的官方版 PuraPily，两者不能共存。

## 更新日志

### v2.7.10（当前）

- **开鸿真全屏（严格链式）**：新增 `utils/DesktopFullscreenBridge.ets` 全局桥；`EntryAbility` 在 `windowStage.loadContent` 回调里取主窗口并注册全屏处理器，按开鸿 x86 实测的严格链序执行：`setWindowLayoutFullScreen(true)` → `setWindowSystemBarEnable([])` → **最后** `setWindowDecorVisible(false)`（前两步会重建 decor，早调会被重置）；退出逆序恢复。仅对 `deviceType=default` 被窗口探测识别为桌面的开鸿设备生效（`isWindowProbedDesktop()`），2in1/PC 仍走 `maximize(ENTER_IMMERSIVE_DISABLE_TITLE_AND_DOCK_HOVER)` 链；全屏期间 `normalizeDesktopWindow()` 不再把窗口还原。
- **修复「我的 → 消息中心」一点击就闪退**：根因是 `components/infra/HdsMiniBarButton.ets` 用 `@Prop` 修饰函数类型 `onButtonClick`，运行时抛 `BusinessError 140115`（`attempt to assign value type: 'function'`）；改为普通成员 `onButtonClick: () => void = () => {}`。
- **视频播放操作改为 PC 网页端习惯**（仅桌面/PC 模式）：
  - 鼠标移动即唤起 / 重置控制栏（`onPcMouseMove`，挂在播放页根节点 `.onMouse`，`MouseAction.Move` 触发；弹层/面板打开、切全屏动画中不触发）；
  - 单击 = 暂停 / 播放（延迟 250ms 以区分双击，不再切换控制栏显隐）；
  - 双击 = 进入 / 退出全屏（`onTD` 中 PC 不再暂停/播放，`onTU` 中 PC 双击走 `toggleFS()`）；
  - 移动端逻辑保持原样（单击显隐控制栏、双击暂停/播放）。
- **控制栏新增音量调节**：`components/VideoControls.ets` 新增 `VolumeControl()`（静音按钮 `volume-mute-toggle` + 0~1 滑块 `volume-slider`），横屏 / 全屏底栏与竖屏半屏（PC）均显示；与手势调音量共用 `vol` / `mute` / 系统音量 / `AppStorage globalVolume/globalMuted`；滑块拖到 0 视为静音并保留上次音量，静音按钮切换静音图标（`ic_public_sound_off` / `ic_public_volume_down`）。
- **关闭弹幕时隐藏弹幕输入栏**：横屏 / 全屏底栏的弹幕输入框在 `isDanmakuEnabled` 为 false 时不再渲染（用空白占位保持右侧按钮组靠右），连刷浮层胶囊的「发弹幕」输入同样隐藏。

### v2.7.9

修复开鸿 x86 PC 真机（`deviceType` 上报为 `default`，此前被当成移动设备）上的两个问题：

- **桌面窗口按窗口形态识别**：`utils/PcDevice.ets` 新增运行时探测（`getWindowStatus()` 为浮动/最大化/分屏，或 `getWindowDecorHeight() > 0`），开鸿 `default` 设备也能走桌面分支；`2in1`/`pc` 仍按设备类型判定。
- **启动不再默认最大化**：桌面窗口启动时不再调用移动端 `setWindowLayoutFullScreen(true)`（开鸿上它会把窗口钉成不可缩放的最大化形态、标题栏与状态栏叠在一起）；改为关闭布局全屏、恢复系统栏与标题栏悬停，并在窗口被系统恢复成最大化/全屏时 `recover()` 还原为普通浮动窗口。之后手动最大化得到的是标准最大化窗口，不会带沉浸式布局的问题。
- **真视频全屏**：桌面窗口进入全屏按严格链序执行——`maximize(ENTER_IMMERSIVE_DISABLE_TITLE_AND_DOCK_HOVER)` → `setWindowLayoutFullScreen(true)` → `setWindowSystemBarEnable([])` → `setSpecificSystemBarEnabled('status', false)` → `setTitleAndDockHoverShown(false, false)` → 最后 `setWindowDecorVisible(false)`（前几步会重建 decor）；退出时逆序恢复并 `recover()`，进入前为最大化则 `maximize(EXIT_IMMERSIVE)`。

### v2.7.8

- **侧栏收起后，展开按钮默认隐藏**：仅在鼠标移到窗口边缘热区时淡入显示（`onHover`，150ms 过渡），移开后消失；触屏设备可直接点击边缘热区展开。
- **未收起时的收起按钮不再遮挡视频**：分隔线中点的圆形 `›` 按钮整体移入侧栏一侧（左缘贴分隔线），与播放器画面零重叠；点击命中区域同步移动，收起/展开行为不变。

### v2.7.7

- 横屏分栏分隔线手柄处新增圆形按钮：点击可收起 / 展开右侧「简介 / 评论 / 相关视频」面板。收起后播放区铺满应用窗口，保留窗口标题栏与任务栏，实现**非全屏沉浸观看**；分隔线拖动调节宽度不受影响。

### v2.7.6

针对开鸿 API 23 PC（2in1）真机反馈的修复：

1. 「设置 → 外观与交互 → 悬浮底栏」默认值改为**关闭**（仍可手动开启）。
2. 修复启动默认沉浸式全屏导致顶栏收起、底栏被任务栏遮挡的问题（PC 上不再调用 `setWindowLayoutFullScreen(true)`，跳过系统栏/方向锁定相关调用，状态栏高度置 0）。
3. 修复播放页底部控件被裁切：PC 窗口改用 `drawableRect`（不含标题栏）计算页面尺寸。
4. 修复播放器上方出现未利用黑条（日间/深色模式）：PC 上 `referenceSafeTop()` 返回 0。
5. 播放页支持**空格键**暂停/继续、鼠标双击暂停/继续；全屏改为**真正的窗口全屏**（`maximize(ENTER_IMMERSIVE_DISABLE_TITLE_AND_DOCK_HOVER)` / `recover()`），并支持 **ESC 键**退出全屏。

### v2.7.5-kaihong（API 23 首版适配）

- 所有 API 26 专属 ArkUI 材质 / 组件（`uiMaterial`、`systemMaterial`、`LazyColumnLayout`、`LazyVWaterFlowLayout`、组件复用池等）降级为 `backgroundBlurStyle` + 半透明底色或 `Column` / `Flex` 布局。
- 移除 HMS 专属 Kit：`UIDesignKit`（`HdsNavigation` / `HdsTabs` / `hdsMaterial`）、`ShareKit`（分享面板 → 剪贴板「复制链接」）、`NearLinkKit`（星闪设备）、`RemoteCommunicationKit`（`rcp` → `http`）。
- 移除 API 23 不存在的权限与接口：`HDR_BRIGHTNESS`（HDR 界面提亮）、`ACCESS_NEARLINK`、`onSystemConfigurationUpdated`（运行中实时跟随系统字号）、`declareDeviceTypesCompatibility`。
- 编译配置切换到 OpenHarmony API 23 SDK，`runtimeOS: OpenHarmony`。

## 与上游相比的行为差异

| 项目 | 上游（HarmonyOS API 26） | 本分支（OpenHarmony API 23） |
| --- | --- | --- |
| 界面材质 | 沉浸光感 / 系统材质 | 系统磨砂 + 半透明底色（外观更朴素，功能不变） |
| 分享 | 系统分享面板 | 视频/直播/评论改为复制链接；图片仅保存到相册 |
| 星闪（NearLink）耳机 | 支持读取与对照 | 已移除（蓝牙功能保留） |
| HDR 视频界面提亮 | 支持 | 不额外提亮 |
| 搜索 / 直播长列表 | API 26 懒加载布局 | `Column` / `Flex` 换行（非懒加载，长列表性能下降） |
| 运行中系统字号变化 | 实时跟随 | 仅启动/切换时对齐一次 |
| 悬浮底栏默认值 | 开启 | 关闭（PC 操作习惯） |
| PC（2in1 / 开鸿桌面）窗口 | 移动端沉浸式 | 常规浮窗启动（不默认最大化）+ 真窗口全屏（开鸿 `default` 走布局全屏→隐藏系统栏→最后隐藏标题栏的严格链）、空格/ESC、鼠标移动唤起控制栏、单击暂停/播放、双击进/退全屏、控制栏音量、可收起侧栏 |

## 构建

### 环境要求

- DevEco Studio（自带 hvigor、node、ohpm）
- **OpenHarmony API 23 SDK**（6.1.0.32；本分支的 `compileSdkVersion` / `targetSdkVersion` / `compatibleSdkVersion` 均为 `"23"`，`runtimeOS` 为 `"OpenHarmony"`）
- 工程 `local.properties` 指向 SDK 根目录（换成你本机路径），例如：

  ```properties
  sdk.dir=D:/OpenHarmony
  ```

  该目录下需存在 `23/`（OpenHarmony API 23 SDK，`ets/oh-uni-package.json` 中 `apiVersion: 23`、`version: 6.1.0.32`）。

### 配置工程

1. 复制构建配置模板：

   ```bash
   cp build-profile.json5.kaihong.example build-profile.json5
   ```

2. 签名（二选一）：
   - 用 DevEco Studio 打开工程，在 **File → Project Structure → Signing Configs** 中登录华为账号自动签名；
   - 或自行准备证书 / Profile / 密钥库，在 `build-profile.json5` 的 `app.signingConfigs` 中填写。
   - 不配置签名也能构建出 `entry-default-unsigned.hap`，但需自行签名后才能安装。

### 命令行构建（Windows / PowerShell 示例）

```powershell
Set-Location <本仓库目录>
$env:NODE_OPTIONS = ""
$env:DEVECO_SDK_HOME = "D:\Program Files\Huawei\DevEco Studio_1\sdk"
$env:PATH = "D:\Program Files\Huawei\DevEco Studio_1\jbr\bin;D:\Program Files\Huawei\DevEco Studio_1\tools\node;" + $env:PATH

node "D:\Program Files\Huawei\DevEco Studio_1\tools\hvigor\bin\hvigorw.js" `
  --mode module -p product=default -p module=entry@default -p buildMode=release `
  assembleHap --analyze=false --no-daemon
```

构建产物位于 `entry/build/default/outputs/default/`：

- `entry-default-signed.hap`（配置了 `signingConfigs` 时生成）
- `entry-default-unsigned.hap`

> 请直接使用 hvigor 产出的 HAP，不要重新压缩/改写包结构：`resources.index` 依赖包内条目的物理偏移，整包重压可能导致安装后桌面找不到应用。

## 安装

```bash
# 首次安装（signed 包）
hdc install PuraPily-2.7.10-kaihong-api23-signed.hap

# 覆盖安装升级（本分支每个版本 versionCode 递增）
hdc install -r PuraPily-2.7.10-kaihong-api23-signed.hap
```

- `unsigned` 包需要先用自己的证书签名（`hap-sign-tool` 或 DevEco 的签名能力）。
- 包名固定为 `com.pura.pili`，覆盖安装会替换设备上同包名的应用。

## 验证情况与已知限制

- 本分支的界面与交互改动在 **MateBook Pro 模拟器（2in1，HarmonyOS 7.0.0 / API 26，x86_64）** 上完成验证：安装启动（浮窗，非最大化）、首页、设置、视频播放页分栏、真窗口全屏 / ESC 退出、空格与双击暂停、侧栏收起与悬停展开按钮等均正常，无 jscrash。
- v2.7.9 针对开鸿真机 `deviceType=default` 的桌面窗口识别与真全屏链序**尚未在开鸿真机验证**（模拟器无法复现开鸿窗口管理器行为）；可用 `hdc shell hilog | grep PcDevice` 查看探测结果（`probe: deviceType=... status=... decor=... desktop=true/false`）与 `FSDBG` 全屏日志确认。
- v2.7.10 在 MateBook Pro 模拟器（2in1，API 26）上验证：消息中心不再闪退（`HdsMiniBarButton` 修复）；鼠标移动唤起控制栏（隐藏状态下移动即出现）；PC 单击暂停/播放（暂停后不切换控制栏）；双击进入真全屏、ESC 退出恢复浮窗；控制栏音量滑块（拖动 0→约 0.9，图标实心↔空心切换）与静音按钮（全屏/浮窗均生效）；关闭弹幕后 `landscape-danmaku-send` 输入框消失、开启后恢复。
- v2.7.10 的开鸿严格全屏链（`DesktopFullscreenBridge` → `EntryAbility` 三步链）**仅对 `isWindowProbedDesktop()` 为 true 的开鸿真机生效**，2in1 模拟器走的是 maximize 链，因此这条仍需在开鸿真机复测。
- 模拟器为无窗口（`-noWindow`）模式，`uinput -M` 的鼠标按键点击注入不生效（`Mouse is invisible`，`-d/-u/-c` 均无反应，仅移动与 `-b` 双击有效），因此按钮点击类验证改用 `uitest uiInput click/drag`（触摸注入，与真实鼠标走同一套 `onClick`/`Slider` 逻辑）。
- 源码已用 **OpenHarmony API 23 SDK** 编译通过（`BUILD SUCCESSFUL`），编译期不再引用任何 API 23 中不存在的 Kit / 符号。
- 模拟器系统为 API 26，与开鸿 API 23 仍有差异：**无法验证开鸿真机上的模块缺失**（如 `MediaKit`、`ArkWeb`、`FormKit`、`NotificationKit`、`BackgroundTasksKit`、`SensorServiceKit`、`IPCKit`、`MultimodalAwarenessKit` 等未在开鸿真机逐一实测）。若真机启动日志提示某模块缺失，需要在启动链做动态导入或降级。
- 直播、番剧、登录（WebView）、离线缓存等依赖上述模块的功能，建议在开鸿真机上按需回归。

## 目录结构

```
.
├── AppScope/                    应用级配置（bundleName、版本号、图标）
├── entry/
│   ├── build-profile.json5      模块构建配置（native abiFilters: arm64-v8a / x86_64）
│   ├── libs/                    ijkplayer HAR 与 x86_64 / arm64-v8a 原生库
│   └── src/main/
│       ├── ets/
│       │   ├── utils/PcDevice.ets       桌面窗口识别（2in1/pc 或按窗口形态识别开鸿 default）
│       │   ├── utils/DesktopFullscreenBridge.ets  开鸿严格全屏链的全局桥（EntryAbility 注册 / 播放页调用）
│       │   ├── utils/KaiCompat.ets      API 23 兼容占位（apiAvailable、KaiReusableInfo）
│       │   ├── utils/GlassMaterial.ets  材质降级实现
│       │   ├── components/SplitPaneLayout.ets  分栏布局与侧栏收起/展开按钮
│       │   └── pages/VideoPlayerPage.ets       播放页（PC 全屏、键盘、侧栏收起）
│       └── module.json5         模块配置（deviceTypes: default / tablet / 2in1）
├── docs/API23_ADAPTATION_REPORT.md   适配报告（缺失 API 对照表 + 各版本改动与验证）
├── build-profile.json5.kaihong.example   OpenHarmony API 23 构建配置模板
├── THIRD_PARTY_NOTICES.md       第三方声明
└── LICENSE                      GNU GPL v3
```

## 许可证与来源说明

- 本项目是 [aryue/PuraPily](https://github.com/aryue/PuraPily) 的修改版，按 **GNU General Public License v3.0**（见 [LICENSE](LICENSE)）分发，不附加任何额外限制。
- 上游 v2.7.5 的完整源码已作为本仓库的第一个提交导入（`Import upstream PuraPily v2.7.5 source`），其后每个提交对应一次适配或修复，可据此追溯全部修改内容与日期；修改摘要另见 [docs/API23_ADAPTATION_REPORT.md](docs/API23_ADAPTATION_REPORT.md)。
- 再分发本分支的二进制或修改版源码时，请同样遵守 GPL v3（提供对应源码、保留许可证与版权声明、注明修改）。
- 第三方组件与资源的许可信息见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 致谢

- 上游作者 [aryue](https://github.com/aryue) 及 PuraPily 贡献者
- 所有上游依赖与资源（ijkplayer、lottie 等）的作者
