## Context

- AI 代码集中在 `lib/data/ai/`（provider adapter、模板、语义搜索、任务运行时、设置模型）、`lib/data/db/ai_db_persistence.dart`、`features/review/ai_*.dart`、`features/settings/ai_*.dart`，另有首页/设置/AI 路由与约 1.2 MB `assets/ai_providers/` 图标。
- `app_preferences.dart`、`home_navigation_resolver.dart`、`home_root_destination_registry.dart`、`app_drawer.dart`、`home_quick_action_navigation.dart`、`app.dart`（macOS 菜单）均有 AI 入口。
- `features/review` 同时包含随机漫步/每日复盘等非 AI 功能，不能整目录删除。

## Goals / Non-Goals

**Goals:**
- 彻底移除 AI 功能与可见入口，应用体积相应下降。
- 删除后项目可编译、测试通过，旧用户升级不因遗留偏好/表崩溃。

**Non-Goals:**
- 不删除统计、热力图、每日复盘、随机漫步等非 AI 功能。
- 不重写设置页或首页导航架构，只做删除与必要的清理。

## Decisions

1. **按引用审计删除**：以 `rg -l` 列出 AI 符号引用，先删除底层 `data/ai`、`data/db/ai_db_persistence.dart`、`state/review` 中 AI 部分，再逐层清理 UI、导航、设置与测试；最终全仓 grep 确认无 AI 入口与资源引用。
2. **共享代码归属**：若 `features/review/daily_review_screen.dart`、随机复盘或设置组件依赖 AI 类型，将非 AI 静态逻辑移入对应 feature 的独立文件后再删除 AI 文件，避免把非 AI 功能一起删掉。
3. **偏好容错**：`AppPreferences.fromJson` 对缺失 AI 字段使用默认值，不新增迁移；已保存 JSON 中多余 AI key 直接忽略。
4. **数据库清理**：`AppDatabase` 移除 AI 表创建与调用；新增一次 migration 执行 `DROP TABLE IF EXISTS` 清理 `ai_memo_policy`、`ai_chunks`、`ai_embeddings`、`ai_index_jobs`、`ai_analysis_tasks` 等 `ai_*` 表，保证旧库升级后不残留大体积数据。
5. **导航枚举清理**：删除 `HomeRootDestination.aiSummary`、`AppDrawerDestination.aiSummary`、`HomeQuickAction.aiSummary` 及其 switch 分支；旧已保存偏好指向已删除枚举时回退到安全默认（例如首页/无快捷动作），不崩溃。
6. **i18n**：删除 AI 相关 key 后重新运行 slang 生成，不手工编辑生成文件。
7. **文档**：README/README_EN 删除 AI 功能描述；`docs/` 中宣传 AI 的截图/文案仅在用户要求时处理，避免扩大改动。

## Dependency Direction

- 变更前：`features/settings`、`features/home`、`features/review`、`app.dart` 依赖 `data/ai` 与 `state/review` 的 AI 部分。
- 变更后：这些依赖全部删除；`data/ai` 不再存在。非 AI 的 review/stats 代码保持在原 feature 内，不新增跨层依赖。
- 不新增 `application -> features`、`state -> features` 或 `core -> 上层` 依赖；删除后运行 architecture guardrails 确认无新增反向依赖。

## Risks / Trade-offs

- **误删非 AI 共享逻辑**：`features/review` 与设置页混合 AI/非 AI 功能。缓解：逐文件审计引用；保留随机复盘、统计、每日复盘并跑相关 focused tests。
- **旧用户升级**：已保存 `showDrawerAiSummary`、AI 设置 JSON、旧 AI 表。缓解：偏好解析容错 + migration DROP 表；写升级测试（旧库/旧 JSON 输入不崩溃）。
- **测试/golden 依赖 AI 文案**：删除后需同步更新或删除纯 AI 测试，避免保留断言 AI 入口的失效测试。
