## Context

- 当前 `android/app/build.gradle.kts` 未配置 `abiFilters`/splits，构建工具脚本 `tool/build_apk.ps1` 支持 `-SplitPerAbi` 但默认未限定 ABI；用户实测 APK 约 67 MB。
- 依赖中包含多套媒体/WebView/相册能力，以及 Windows 专用依赖（如 `media_kit_libs_windows_video`、`camera_windows`、`webview_windows`、`window_manager` 等）。
- AI 资源 `assets/ai_providers/` 约 1.2 MB 由 `remove-ai-features` 删除。
- 本机 tx 资源有限，构建在 gb 或 GitHub Actions 执行。

## Goals / Non-Goals

**Goals:**
- 只产出 `arm64-v8a` 单 ABI release APK。
- 在不破坏核心功能的前提下尽可能缩小 APK：删除未使用资源与依赖、去掉重复栈、开启 R8/资源收缩。
- 给出可复现的体积审计与构建验证记录（构建前后大小、各组成占比、安装/启动验证）。

**Non-Goals:**
- 不改变 Memos 同步/API 行为与离线数据结构。
- 不为了体积删除用户依赖的核心功能（如附件、图片预览、本地库、WebDAV）；若某库移除会影响功能，先列给用户确认。
- 不做 App Bundle/Play 上架优化以外的发布流程改造。

## Decisions

1. **ABI 限定**：在 `android/app/build.gradle.kts` 的 `defaultConfig`/release 配置加入 `ndk { abiFilters += "arm64-v8a" }`；构建命令使用 `flutter build apk --release --flavor <play|full> --target-platform android-arm64`，不生成 universal APK。验证 `unzip -l` 中 `lib/` 仅有 `arm64-v8a`。
2. **体积审计先行**：在应用 `remove-ai-features` 与基础 arm64 配置后先构建基线 APK，用 `unzip -l`/`apkanalyzer` 按 `lib/`、`assets/`、`res/`、`classes*.dex`、`META-INF` 汇总 top 条目，保存到 change 目录的实现说明/报告。
3. **资源删除**：删除 AI 资源、未引用图片/splash 重复文件、未使用 asset 声明；每次删除以 `rg` 确认无代码引用。
4. **依赖裁剪**：逐个核对依赖是否在 Android 路径可达：
   - 仅 Windows 插件的依赖不进入 Android 原生库，确认无 Android 侧注册后保留或条件化；若确认完全无用则删除。
   - 重复媒体/WebView/相册栈：确认当前实际使用的实现，移除未使用的一套；会影响功能的候选（如视频预览、相册选图、应用内 WebView）先列清单给用户确认再删。
   - 对移除依赖做 `flutter pub get` 依赖解析与编译验证，避免残留 import。
5. **R8/资源收缩**：在 release buildType 启用 `isMinifyEnabled = true`、`isShrinkResources = true`，保留 ProGuard 规则；构建后 smoke 验证启动与核心页面，如遇反射/序列化问题补 keep 规则而非直接关闭。
6. **构建位置**：优先 gb（`/data/home/...` Flutter/Android 工具链），不可用时用 fork `AnabasisXu/memoflow` 的 GitHub Actions `workflow_dispatch` 手动触发；不修改上游仓库。
7. **产物命名与交付**：APK 文件名包含项目名与提交号（如 `memoflow-<sha>-arm64.apk`），同时给出 SHA256；交付路径与下载方式遵循本机交付规则。

## Risks / Trade-offs

- **R8 误删反射类**：Gson/SQLite/插件可能依赖反射。缓解：保留现有 ProGuard 规则，失败时补 keep 规则并重新验证。
- **移除依赖导致功能回退**：媒体/WebView/相册存在多套实现，误删会丢功能。缓解：先审计引用与运行路径，列出影响清单让用户确认后再删；保留至少一套可用实现。
- **构建环境缺失**：gb 可能没有完整 Android SDK/Flutter 版本匹配（仓库要求 Flutter 3.41.9 / CI 3.38.5）。缓解：先探测 gb 工具链；不可用则启用 fork Actions 构建并记录实际版本。
- **体积收益不确定**：依赖裁剪收益需实测。缓解：每步基于 APK 组成审计，记录前后数字，不臆测。
