## 1. 基线与工具链确认

- [ ] 1.1 探测 gb 的 Flutter/Android SDK/Java/NDK 与磁盘空间，确认可构建版本（仓库期望 Flutter 3.41.9 或 CI 3.38.5）；记录结果，若不可用改为 fork GitHub Actions。
- [ ] 1.2 在 `remove-ai-features` 完成后构建一次 arm64 基线 APK（`--target-platform android-arm64`），记录体积与 SHA256。
- [ ] 1.3 用 `unzip -l` 或 `apkanalyzer` 列出 APK 组成 top 项（native libs、assets、dex、resources），写入实现说明。

## 2. 单 ABI 配置

- [ ] 2.1 在 `android/app/build.gradle.kts` 限定 release `arm64-v8a`（`ndk.abiFilters`），保持 `play` / `full` flavor 与现有签名逻辑不变。
- [ ] 2.2 调整 `tool/build_apk.ps1`（如需要）使 Android 构建默认/可选 arm64 单 ABI，不生成 universal/其他 ABI。
- [ ] 2.3 验证 APK 内 `lib/` 只包含 `arm64-v8a`。

## 3. 资源与依赖裁剪

- [ ] 3.1 删除未引用资源与 `pubspec.yaml` 无用 asset 条目；确认 AI 资源已由 `remove-ai-features` 删除且不在 APK 中。
- [ ] 3.2 审计 `pubspec.yaml` 依赖在 Android 的实际引用；列出可删除的未使用/重复依赖及影响，涉及用户可见功能移除的候选先给用户确认。
- [ ] 3.3 执行确认后的依赖删除，清理 `pubspec.lock` 并运行 `flutter pub get`。
- [ ] 3.4 在 release buildType 启用 R8 minify 与 resource shrink，保留必要 ProGuard rules，构建并 smoke 验证启动与核心页面。

## 4. 构建、验证与交付

- [ ] 4.1 在 gb 或 fork GitHub Actions 构建 arm64 release APK（明确 flavor），记录最终体积、SHA256、提交号与构建日志。
- [ ] 4.2 验证 APK：`unzip -l` 仅 arm64、AI 资源不存在、签名/包信息可读；在可用真机或模拟器上安装并验证新建/编辑/提交 memo、搜索、同步、快捷键。无法安装时记录限制。
- [ ] 4.3 运行 `flutter analyze`、architecture guardrails 与核心 focused tests，确认裁剪无回归。
- [ ] 4.4 将 APK 复制到交付目录，命名含项目名与提交号，给出绝对路径与 SHA256；如用户需要公网下载链接，按 Caddy 反代流程部署并验证。
