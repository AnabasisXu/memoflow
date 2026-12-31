## Why

当前快捷键只在桌面端生效，入口被 `isDesktopShortcutTargetPlatform()` 限制为 Windows / macOS；Android 外接实体键盘、蓝牙键盘完全不可用。用户要求 Android 实体/蓝牙键盘可用，并且所有动作可自定义。

## What Changes

- 新增 Android 实体/蓝牙键盘快捷键能力：在 Android 应用内响应实体键盘事件，覆盖新建 memo、搜索、导航切换、提交、刷新、快速输入/录音、返回、设置、应用锁、快捷键总览、编辑器格式化等动作。
- 复用现有 `DesktopShortcutAction` / `DesktopShortcutBinding` 模型与匹配语义，把平台无关的绑定、序列化、匹配逻辑从 `core/desktop/` 抽到平台中立的 shortcut seam；桌面端与 Android 共用一份默认值和持久化数据，不新增第二套快捷键存储。
- 在 Android 设置页提供“快捷键”入口，复用现有快捷键设置界面；捕获按键支持 Android 实体键盘（含 Ctrl/Alt/Shift/Meta 组合），支持恢复默认，保存后立即生效。
- 输入框聚焦时保护文本编辑：普通字符与未绑定按键不拦截，仅命中已配置绑定且不破坏 IME/文本输入时触发动作；`publishMemo` 默认不抢占普通 `Enter` 换行。
- 明确桌面专属动作（`toggleFlomo` 窗口显隐、全局 `quickRecord` 系统热键）在 Android 上不显示或降级为应用内动作，避免出现无法生效的设置项。
- 增加焦点/导航层 guardrail 测试，防止 shortcut dispatch 引入 `application -> features` 等新的反向依赖。

## Capabilities

### New Capabilities

- `android-hardware-keyboard-shortcuts`: Android 实体/蓝牙键盘应用内快捷键的触发范围、默认绑定、冲突处理、文本输入保护与设置入口。

### Modified Capabilities

- `desktop-kernel-behavior`: 现有桌面快捷键绑定与匹配逻辑抽到平台中立 seam 后，桌面行为保持不变。

## Impact

- Affected code:
  - `memos_flutter_app/lib/core/desktop/shortcuts.dart`（或拆分出的平台中立 shortcut 模块）
  - 新增 Android 快捷键 dispatcher / coordinator 与设置入口
  - `memos_flutter_app/lib/features/settings/desktop_shortcuts_settings_screen.dart`
  - `memos_flutter_app/lib/features/settings/settings_screen.dart` 等设置分组
  - `memos_flutter_app/lib/features/memos/` 输入面与列表快捷键接入
  - `memos_flutter_app/lib/features/desktop/quick_input/`（仅应用内动作复用）
  - `memos_flutter_app/test/` 下 focused tests 与 architecture guardrails
  - `memos_flutter_app/lib/i18n/`（Android 可见的快捷键文案）
- API impact: 不修改 Memos server API，不触碰 `memos_flutter_app/lib/data/api`。
- Data impact: 复用现有 `desktopShortcutBindings` 持久化结构与 `DevicePreferences`，不做破坏性 schema migration；仅新增必要的 Android 默认值/动作映射。
- Commercial/public boundary: 不引入 subscription、billing、entitlement、paywall、StoreKit、private overlay 或 `AccessDecision.source` 业务分支。
- Architecture phase: `evolve_modularity`；触及 checklist `1.`、`2.`、`3.`、`4.`、`10.`。实现必须把 shared binding 逻辑移出 screen/widget/desktop 专用文件，新增反向依赖 guardrail，并保持或改善现有分层。
