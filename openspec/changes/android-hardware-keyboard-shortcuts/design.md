## Context

- 现有快捷键实现位于 `memos_flutter_app/lib/core/desktop/shortcuts.dart`，仅当 `defaultTargetPlatform` 为 Windows 或 macOS 时启用；设置界面为 `DesktopShortcutsSettingsScreen`，数据存于 `DevicePreferences.desktopShortcutBindings`。
- Android 端已有 `android-memo-keyboard-resume` 相关键盘恢复逻辑，但没有快捷键分发层。
- Flutter 在 Android 上可收到实体键盘的 `KeyEvent`/`Shortcuts` 事件；外接键盘通常带 Ctrl/Alt/Shift/Meta，但默认没有桌面窗口概念。

## Goals / Non-Goals

**Goals:**
- Android 实体/蓝牙键盘在应用内触发所有非桌面专属快捷键，绑定可自定义、可恢复默认、立即生效。
- 桌面行为不回归，桌面与 Android 共用同一套绑定模型与持久化。
- 文本输入、IME、普通 `Enter` 换行不被快捷键误伤。

**Non-Goals:**
- 不做 Android 系统级全局热键（后台唤醒/托盘不存在），`quickRecord` 在 Android 只作为应用内动作。
- 不改变 Memos API、不同步快捷键到服务器。
- 不重写桌面窗口管理与 macOS 菜单命令通道。

## Decisions

1. **平台中立 seam**：在 `core/` 新增平台中立快捷键绑定/匹配/序列化模块；`core/desktop/shortcuts.dart` 保留桌面专属动作映射、`hotkey_manager` 注册与菜单标签，改为 re-export/委托，避免重复默认值。`core` 不导入 `state`/`application`/`features`/`data`。
2. **Android 分发位置**：在 composition root（`app.dart`）注入 shortcut 回调/意图接口，由焦点层 `Focus`/`Shortcuts` 统一监听硬件键盘，再把语义动作交给现有导航/列表/编辑器控制器；不在 screen 内各自监听全局按键。分发层只依赖抽象 intent handler，避免 `application -> features` 反向依赖。
3. **动作范围**：Android 支持 `search`、`newMemo`（或现有 `quickInput`）、`quickRecord`（应用内）、`refresh`、`backHome`、`openSettings`、`enableAppLock`、`shortcutOverview`、`previousPage`、`nextPage`、`publishMemo`、`bold`、`underline`、`highlight`、`unorderedList`、`orderedList`、`undo`、`redo`；`toggleFlomo` 在 Android 设置页隐藏。新增 `newMemo` 动作若与 `quickInput` 语义重叠，需映射到现有“新建 memo / 聚焦输入区”路径而不重复造 action。
4. **默认绑定**：沿用桌面默认值以便记忆（例如 `Ctrl+K` 搜索、`Ctrl+Shift+N` 快速输入、`Ctrl+R` 刷新、`Ctrl+,` 设置、`Ctrl+Enter` 提交、`Ctrl+B` 加粗等），Android 以 `Ctrl` 作为 primary modifier；`quickRecord` 默认绑定在应用内触发录音输入。
5. **输入保护**：文本输入框聚焦时，快捷键分发只消费已绑定的组合键；不带修饰键的字符、`Enter`、方向键、退格不拦截；`publishMemo` 不匹配 plain `Enter`。IME 组合输入期间不触发快捷键。
6. **设置界面复用**：`DesktopShortcutsSettingsScreen` 改为平台中立命名/入口（可保留类名避免大范围改名），Android 设置页显示“快捷键”，说明文案按平台显示；捕获对话框在 Android 上监听硬件键盘事件而非只支持桌面键位。
7. **持久化**：继续使用 `DevicePreferences` 现有 key 和 `DesktopShortcutBinding.toJson/fromJson`，不做迁移；未配置的动作使用平台默认值。

## Dependency Direction

- 变更前：`features/settings`、`features/memos`、`application/desktop` 直接依赖 `core/desktop/shortcuts.dart`。
- 变更后：平台中立 binding/matching 下沉到 `core/` 新模块；`core/desktop` 仅做桌面适配。Android 分发通过 `app.dart` 注入的 intent handler 回调，不新增 `application -> features`、`state -> features` 或 `core -> 上层` 依赖。
- 新增 architecture guardrail 测试：快捷键 core 模块禁止 import 上层；Android shortcut dispatcher 禁止 import `features/` 具体屏幕。

## Risks / Trade-offs

- **IME 与硬件键盘冲突**：部分输入法会转发或吞掉按键。缓解：只在根焦点层处理匹配的修饰键组合，默认绑定避免单键/纯字母；focused tests 覆盖输入框聚焦场景。
- **焦点丢失/对话框**：对话框、底部弹层打开时的分发优先级需要定义。缓解：由最上层 `ModalRoute` 或显式 focus scope 决定，全局动作在非文本输入面生效，编辑器动作仅在编辑器焦点内生效。
- **rename 引发大范围改动**：保留旧文件/类名的薄适配层，只迁移绑定与匹配核心，减少回归面。
