# android-arm64-release-size

## ADDED Requirements

### Requirement: Android release APK 只包含 arm64-v8a

Android release 构建 SHALL 只产出 `arm64-v8a` 单 ABI 的 APK，不包含其他 ABI 或 universal APK。

#### Scenario: APK 原生库仅 arm64

- **GIVEN** 已构建 Android release APK
- **WHEN** 解压并检查 `lib/` 目录
- **THEN** 仅存在 `arm64-v8a` 子目录，不存在 `armeabi-v7a`、`x86_64` 等其他 ABI

#### Scenario: 构建命令显式限定 ABI

- **GIVEN** 开发者或 CI 执行 Android release 构建
- **WHEN** 触发构建脚本或 workflow
- **THEN** 构建参数或 Gradle 配置限定 `arm64-v8a`，不会生成 universal APK

### Requirement: APK 体积裁剪可复现

APK SHALL 不包含未使用资源与依赖，并 SHALL 通过可复现的审计记录体积变化。

#### Scenario: 未使用资源不进入 APK

- **GIVEN** 已删除未引用资源与 `assets/ai_providers/`
- **WHEN** 构建 APK 并检查 assets
- **THEN** 这些资源不出现在 APK 中，`pubspec.yaml` 无对应失效声明

#### Scenario: 裁剪前后体积有记录

- **GIVEN** 完成 arm64 基线构建与裁剪后构建
- **WHEN** 查看实现说明
- **THEN** 记录两次 APK 的字节大小、SHA256、APK 组成 top 清单与删除项清单

### Requirement: 裁剪后功能可用

裁剪后的 APK SHALL 保持核心功能可用，包括新建/编辑/提交 memo、搜索、同步、附件与快捷键。

#### Scenario: 核心流程 smoke 验证

- **GIVEN** 裁剪后的 arm64 APK 安装在可用设备或模拟器
- **WHEN** 用户执行新建 memo、编辑提交、搜索、同步与硬件键盘快捷键操作
- **THEN** 各操作正常完成且无启动崩溃
