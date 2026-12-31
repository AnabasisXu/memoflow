## Why

用户要求彻底去掉 AI 功能：保留与 AI 无关的核心 memo、离线同步、Markdown、提醒、导入导出、WebDAV、本地库、统计与随机复盘等能力，删除全部 AI 代码、入口、资源、设置、数据库表与依赖。

## What Changes

- 删除 `memos_flutter_app/lib/data/ai/` 全部代码与 `assets/ai_providers/`（约 1.2 MB）资源；移除 `pubspec.yaml` 对应 asset 声明。
- 删除 AI 功能界面与状态：`features/review/ai_*.dart`、`features/settings/ai_*.dart`、AI 专用的 `state`/`application` 代码及其测试。
- 移除首页 Drawer、快捷动作、导航注册表、macOS 菜单命令中所有 AI 入口；移除 `aiSummary` 相关 `HomeRootDestination` / `AppDrawerDestination` / `HomeQuickAction` 分支。
- 删除 AI 设置与偏好字段（如 `showDrawerAiSummary`、`aiSummaryAllowPrivateMemos` 及 AI 设置迁移逻辑）；旧偏好 JSON 中的未知字段保持容错忽略，不做数据保留。
- 删除 `ai_*` 数据库表定义、读写代码与迁移代码；升级后旧 AI 表通过 migration DROP（或新库不再创建），旧 AI 数据直接丢弃。
- 删除 AI 相关 i18n 文案并重新生成 slang 输出；更新 README / README_EN 功能描述。
- 保留与 AI 无关的统计、每日复盘、随机复盘能力；实现时先审计 `features/review` 与 `daily_review_screen.dart` 是否存在被 AI 依赖的共享代码，必要时拆出非 AI 部分。
- 检查并移除仅被 AI 使用的依赖（如有），不改动 Memos API 层与公开仓库商业边界。

## Capabilities

### New Capabilities

- `no-ai-features`: 定义无 AI 版本的能力边界：应用内无任何 AI 入口、设置、网络请求、资源、数据库表与文案。

### Modified Capabilities

- `ai-summary-settings-routing`: 该能力随 AI 功能整体移除。

## Impact

- Affected code:
  - `memos_flutter_app/lib/data/ai/**`
  - `memos_flutter_app/lib/data/db/ai_db_persistence.dart`、`app_database.dart`、`app_database_write_dao.dart`
  - `memos_flutter_app/lib/features/review/ai_*.dart`、`features/settings/ai_*.dart`
  - `memos_flutter_app/lib/features/home/*`（drawer / quick action / root destination registry）
  - `memos_flutter_app/lib/data/models/app_preferences.dart`、`resolved_app_settings.dart`、`device_preferences.dart`
  - `memos_flutter_app/lib/app.dart`、macOS 菜单命令通道中的 AI 路由
  - `memos_flutter_app/lib/i18n/**`、`memos_flutter_app/test/**`
  - `memos_flutter_app/pubspec.yaml`（assets）
  - `README.md`、`README_EN.md`、相关 docs
- API impact: 不修改 Memos server API，不触碰 `memos_flutter_app/lib/data/api`；仅删除对 AI 第三方服务的调用。
- Data impact: 删除 `ai_*` 表与 AI 相关偏好键；旧本地数据按用户确认直接丢弃，升级过程不得因旧字段/旧表崩溃。
- Commercial/public boundary: 不引入 subscription、billing、entitlement、paywall、StoreKit、private overlay 或 `AccessDecision.source` 业务分支。
- Architecture phase: `evolve_modularity`；触及 checklist `2.`、`4.`、`10.`。删除 AI 后需清理因此暴露的共享代码归属问题，避免非 AI 逻辑继续藏在 AI screen 文件中。
