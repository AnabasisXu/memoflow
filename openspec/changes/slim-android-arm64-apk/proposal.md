## Why

用户要求 Android 安装包只保留 `arm64-v8a`，并把能删的都删掉以缩小 APK。当前 APK 约 67 MB，包含多 ABI、AI Provider 图标和若干未在 Android 使用或重复的依赖/资源。本 change 负责构建配置、资源与依赖裁剪、体积审计与 APK 产出验证。

## What Changes

- Android release 构建限定 `arm64-v8a` 单 ABI：在 Gradle 配置（`ndk.abiFilters`）与构建命令（`--target-platform android-arm64`）双重保证；产物为单个 arm64 APK（保持 `play` / `full` flavor 现有约定）。
- 删除 AI 资源（由 `remove-ai-features` 完成，本 change 验证其在 APK 中消失）与其余未引用资源；清理 `pubspec.yaml` assets 中无用条目。
- 审计 APK 构成（`lib/`、`assets/`、`dex`、`resources`、字体）并输出 top 占用清单；对可安全移除的依赖/资源做删除或按平台隔离。
- 审计重复与未使用的插件依赖：例如 `media_kit` 与 `video_player`/`just_audio` 双栈、`flutter_inappwebview` 与 `webview_flutter`、`wechat_assets_picker` 与 `image_picker`、仅 Windows 使用的包；删除 Android 不使用的依赖或重复实现，涉及移除用户可见能力的项目在改动前列出清单给用户确认。
- 启用 release R8 压缩与资源收缩（`isMinifyEnabled` / `isShrinkResources`，配合现有 `proguard-rules.pro` 保留必要 Gson 规则），验证功能不回归。
- 在 gb 或 GitHub Actions（fork `AnabasisXu/memoflow`）构建 arm64 release APK，记录构建前后体积、SHA256 与产物路径。
- 保持公开仓库边界与现有 flavor/签名配置不变；不引入私有/商业逻辑。

## Capabilities

### New Capabilities

- `android-arm64-release-size`: Android release APK 的单 ABI 约束、体积基线、资源/依赖裁剪规则与验证方式。

### Modified Capabilities

（无）

## Impact

- Affected code:
  - `memos_flutter_app/android/app/build.gradle.kts`
  - `memos_flutter_app/android/app/proguard-rules.pro`
  - `memos_flutter_app/pubspec.yaml`（移除未使用 asset / 依赖）
  - `memos_flutter_app/tool/build_apk.ps1`（如需要默认 arm64 单 ABI）
  - 可能涉及的未使用资源文件
  - `.github/workflows/build_release_apk.yml`（仅在需要 fork CI 构建时调整）
- API impact: 不修改 Memos server API。
- Data impact: 无数据库 schema 变更（AI 数据清理归 `remove-ai-features`）。
- Commercial/public boundary: 不引入 subscription、billing、entitlement、paywall、StoreKit、private overlay 或 `AccessDecision.source` 业务分支。
- Architecture phase: `evolve_modularity`；本 change 不新增反向依赖；删除依赖后需确认 `test/architecture` 仍通过。
- 交付约束：构建在 gb 或 GitHub Actions 执行，本机（tx）不跑重型 Flutter/Android 构建。
