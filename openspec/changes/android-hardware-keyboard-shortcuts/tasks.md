## 1. 调研与边界确认

- [ ] 1.1 通读 `lib/core/desktop/shortcuts.dart`、`lib/features/settings/desktop_shortcuts_settings_screen.dart`、`desktop_shortcuts_overview_screen.dart`、`lib/features/memos/memos_list_desktop_shortcut_delegate.dart`、编辑器输入面，列出当前所有 action、默认绑定、消费入口。
- [ ] 1.2 确认 Android 现有键盘处理（`android_memo_keyboard_resume_controller.dart`、`MainActivity.kt`）不冲突，记录 Flutter 在 Android 上收硬件键盘事件的验证结果（可用 focused widget test 或实际键盘）。
- [ ] 1.3 确认 `DevicePreferences.desktopShortcutBindings` 持久化与 `ResolvedAppSettings` 读取链路，决定是否需要新增 action 字段。

## 2. 平台中立 shortcut seam

- [ ] 2.1 在 `memos_flutter_app/lib/core/` 抽出平台中立绑定模型、默认值、匹配、序列化与格式化 helper；`core/desktop/shortcuts.dart` 委托该模块，保持桌面 API 行为不变。
- [ ] 2.2 为 `newMemo` / 快速输入 / 应用内快速录音确认 action 语义与映射；在 Android 上隐藏 `toggleFlomo` 等桌面专属项。
- [ ] 2.3 增加 architecture guardrail，确保新 core 模块不 import 上层，shortcut dispatcher 不 import `features/` 具体屏幕。

## 3. Android 分发与接入

- [ ] 3.1 在 `app.dart` / root `Focus` 或 `Shortcuts` 层实现 Android 硬件键盘监听与 intent 分发，文本输入/IME 组合期间不误触发，plain `Enter` 不触发提交。
- [ ] 3.2 将 dispatch intent 接到现有导航、列表、编辑器、快速输入、应用锁、设置、快捷键总览控制器；编辑器格式化快捷键在编辑器焦点内生效。
- [ ] 3.3 确保普通导航键与系统返回键行为不变，弹层/对话框打开时快捷键优先级符合 design 约定。

## 4. 设置界面与持久化

- [ ] 4.1 Android 设置页新增“快捷键”入口，复用 `DesktopShortcutsSettingsScreen`（必要时平台中立改名），文案按平台适配。
- [ ] 4.2 捕获对话框支持 Android 实体键盘按键，保存后立即刷新分发绑定；恢复默认对 Android 同样生效。
- [ ] 4.3 补齐 Android 可见的 i18n 文案并重新生成 slang 输出。

## 5. 测试与验证

- [ ] 5.1 增加 focused unit/widget tests：桌面现有 binding 行为不变、Android 默认绑定、自定义绑定立即生效、输入框聚焦/IME 保护、plain Enter 不提交、桌面专属 action 在 Android 隐藏。
- [ ] 5.2 运行 focused tests 与 `flutter analyze`；运行 `test/architecture` guardrails。
- [ ] 5.3 在 Android 真机或可用的外接键盘环境验证实际按键（至少覆盖搜索、新建、提交、格式化、返回/导航）；无法真机时记录验证限制。
