## 1. 审计与清单

- [ ] 1.1 以 `rg -l` 列出所有 `data/ai`、AI 设置/界面/状态/DB/偏好/导航/菜单/i18n/测试引用，形成删除清单；区分非 AI 共享代码（每日复盘、随机复盘、统计）。
- [ ] 1.2 确认 AI 功能是否引入独有 pubspec 依赖；列出可随 AI 一起移除的依赖与 asset 声明。

## 2. 删除 AI 底层与数据

- [ ] 2.1 删除 `memos_flutter_app/lib/data/ai/**`、`lib/data/db/ai_db_persistence.dart` 及 `app_database` / `app_database_write_dao` 中 AI 表创建与读写引用。
- [ ] 2.2 添加或更新 migration：对旧库 DROP `ai_*` 表，确保升级不保留 AI 数据且不报错。
- [ ] 2.3 删除 `AppPreferences`、`ResolvedAppSettings`、`DevicePreferences` 中 AI 字段与解析/序列化；确认旧 JSON 含多余字段时可正常加载并回退默认值。
- [ ] 2.4 删除 `state/review` 及其他目录下 AI 专用 provider/service 代码，保留随机复盘/统计/每日复盘非 AI 逻辑。

## 3. 删除 AI 界面与入口

- [ ] 3.1 删除 `features/review/ai_*.dart` 与 `features/settings/ai_*.dart`（含 AI provider logo/settings/wizard/proxy/route/user profile 等）及对应测试。
- [ ] 3.2 移除首页 drawer、快捷动作、`HomeRootDestination`/`AppDrawerDestination`/`HomeQuickAction`、导航 resolver、`app.dart` macOS 菜单中的 AI 入口与分支；旧偏好指向已删除项时安全回退。
- [ ] 3.3 删除 `assets/ai_providers/` 与 `pubspec.yaml` 中对应 asset 声明；删除仅 AI 使用的其他资源。
- [ ] 3.4 删除 AI 相关 i18n key 并重新生成 slang 输出；删除/更新纯 AI 测试与断言。
- [ ] 3.5 更新 `README.md` / `README_EN.md` 中 AI 功能描述，删除 AI 相关能力宣传。

## 4. 验证

- [ ] 4.1 全仓 grep 确认无残留 `data/ai`、`ai_providers`、`aiSummary`、`AiSettings`、`ai_*` 表/入口引用（历史迁移中明确保留的 DROP 语句除外）。
- [ ] 4.2 增加 focused tests：旧偏好 JSON 含 AI 字段可正常加载；旧数据库含 `ai_*` 表升级后表被删除；随机复盘/统计/每日复盘仍可用。
- [ ] 4.3 运行 `flutter analyze`、architecture guardrails 与受影响 focused tests；记录结果。
- [ ] 4.4 构建 Android arm64 APK，确认 `assets/ai_providers` 不再出现在产物中，并记录体积变化。
