# desktop-kernel-behavior

## ADDED Requirements

### Requirement: Shortcut bindings SHALL be platform neutral

系统 SHALL 将快捷键绑定模型、默认值、序列化与按键匹配放在平台中立的 `core` 模块中，桌面端与 Android 共用同一实现。

#### Scenario: Desktop and Android resolve the same binding

- **GIVEN** 同一份持久化的快捷键绑定数据
- **WHEN** 桌面端与 Android 分别解析并匹配该绑定
- **THEN** 两端使用相同的 keyId、修饰键语义与序列化格式

#### Scenario: Desktop hotkey registration remains an adapter

- **GIVEN** 桌面端注册系统级 quick record 热键
- **WHEN** 快捷键绑定变更
- **THEN** 桌面适配层仍负责调用系统热键注册，平台中立模块不依赖桌面插件或 feature/state/application 层
