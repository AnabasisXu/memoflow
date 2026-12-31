# android-hardware-keyboard-shortcuts

## ADDED Requirements

### Requirement: Android 实体键盘应用内快捷键

系统 SHALL 在 Android 设备连接实体或蓝牙键盘时，于应用内响应已配置的快捷键绑定并触发对应动作。

#### Scenario: 未聚焦文本输入时触发全局动作

- **GIVEN** Android 设备连接了实体键盘，应用处于首页且焦点不在文本输入框
- **WHEN** 用户按下已绑定的搜索快捷键
- **THEN** 应用打开搜索并聚焦搜索输入框

#### Scenario: 文本输入框聚焦时保护编辑

- **GIVEN** 文本输入框已聚焦
- **WHEN** 用户输入普通字符或按下未绑定的按键
- **THEN** 按键仅作为文本输入或默认编辑行为处理，不触发全局快捷键

#### Scenario: 普通 Enter 不触发提交

- **GIVEN** memo 编辑器已聚焦，提交快捷键为默认绑定
- **WHEN** 用户按下不带修饰键的 Enter
- **THEN** 编辑器换行而不提交 memo

#### Scenario: 配置的提交快捷键提交 memo

- **GIVEN** 用户在快捷键设置中为提交动作配置了有效绑定
- **WHEN** 在编辑器聚焦时按下该绑定
- **THEN** 编辑器执行一次提交

### Requirement: 快捷键自定义与持久化

系统 SHALL 在 Android 设置页提供快捷键配置入口，允许用户修改、恢复默认并持久化绑定，修改后立即生效且重启后保留。

#### Scenario: 修改绑定立即生效

- **GIVEN** 用户在 Android 快捷键设置页修改了搜索快捷键并保存
- **WHEN** 返回首页按下新绑定
- **THEN** 搜索动作按新绑定触发

#### Scenario: 桌面与 Android 共用持久化

- **GIVEN** 设备偏好中已保存快捷键绑定
- **WHEN** 应用在 Android 或桌面端读取绑定
- **THEN** 使用同一份 `desktopShortcutBindings` 持久化数据与统一解析逻辑

### Requirement: 平台专属动作边界

系统 SHALL 在 Android 上不显示或降级仅桌面可用的快捷键动作，且不提供无法生效的设置项。

#### Scenario: 隐藏桌面窗口显隐动作

- **GIVEN** 用户在 Android 打开快捷键设置页
- **WHEN** 设置页列出可配置动作
- **THEN** 不显示仅用于桌面窗口显示/隐藏的动作

#### Scenario: 快速录音作为应用内动作

- **GIVEN** Android 设备连接实体键盘
- **WHEN** 用户按下应用内快速录音快捷键
- **THEN** 应用内启动快速录音输入，而不是注册系统全局热键
