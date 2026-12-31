# no-ai-features

## ADDED Requirements

### Requirement: 无 AI 入口

应用 SHALL 不向用户展示任何 AI 功能入口、设置页、快捷动作或专用导航项。

#### Scenario: 首页与导航无 AI 入口

- **GIVEN** 用户打开应用首页或导航抽屉
- **WHEN** 查看可用入口与快捷动作
- **THEN** 不出现 AI 总结、AI 报告、AI 设置、AI Provider 或语义搜索入口

#### Scenario: 设置页无 AI 分组

- **GIVEN** 用户打开设置页
- **WHEN** 浏览设置项
- **THEN** 不出现 AI 服务、AI 路由、AI 代理、AI 用户资料等设置项

### Requirement: 无 AI 资源与网络调用

应用 SHALL 不包含 AI Provider 图标等专属资源，且不再向任何 AI 服务发起请求。

#### Scenario: 安装包不包含 AI 资源

- **GIVEN** 构建产出的 Android APK
- **WHEN** 检查 assets 目录
- **THEN** 不存在 `assets/ai_providers/` 相关文件

#### Scenario: 不发起 AI 请求

- **GIVEN** 用户使用无 AI 版本
- **WHEN** 进行搜索、创建、同步等正常操作
- **THEN** 应用不发起任何 AI Provider、embedding 或 AI 分析请求

### Requirement: 旧数据安全丢弃

应用 SHALL 在升级时安全忽略或清理旧 AI 偏好与数据库表，不因遗留数据崩溃。

#### Scenario: 旧偏好包含 AI 字段

- **GIVEN** 设备上保存了包含 AI 字段（如 `showDrawerAiSummary`）的旧偏好 JSON
- **WHEN** 应用升级后读取偏好
- **THEN** 应用忽略未知 AI 字段并以默认值启动

#### Scenario: 旧数据库包含 AI 表

- **GIVEN** 本地数据库存在 `ai_*` 表
- **WHEN** 应用升级并初始化数据库
- **THEN** migration 删除这些 `ai_*` 表，应用正常工作
