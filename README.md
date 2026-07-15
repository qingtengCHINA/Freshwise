<p align="center">
  <img src="./assets/readme/hero.svg" width="100%" alt="鲜知：本地优先的食品保鲜管理 iOS App，将食品照片、保质期和本地提醒连接成一条可执行的清单。">
</p>

<p align="center">
  <strong>iOS 17+ · Swift 5 · SwiftUI · SwiftData · 本地优先</strong>
</p>

<p align="center">
  <a href="#快速开始">快速开始</a> ·
  <a href="#核心能力">核心能力</a> ·
  <a href="#技术架构">技术架构</a> ·
  <a href="#项目边界">项目边界</a>
</p>

# 鲜知

**鲜知**是一款本地优先的食品保鲜管理 iOS App。它把家里的食物、饮料、水果、剩菜和包装食品整理成可扫描的库存，并根据购买日期、开封日期、保质期和存放位置，告诉你今天最应该处理什么。

它支持手动录入，也支持拍照识别包装文字、营养成分和保质期。识别结果被约束为系统可理解的 JSON 字段，随后由 App 计算到期日、保存到 SwiftData，并安排本地通知。

> 设计原则：先看真实风险，再做下一步行动；AI 是录入助手，不替用户判断食品是否安全。

## 真实界面

这些页面来自项目内保存的 Stitch 设计输出，覆盖首页、库存、AI 添加、食物详情和统计报告。

<p align="center">
  <img src="./Resources/Stitch/screens/2095aefb2ef94fb28e2df69655e55ff6.png" width="170" alt="鲜知首页：今天优先处理和库存概览">
  <img src="./Resources/Stitch/screens/5e32454735c54195bad6d2913dbfc225.png" width="170" alt="鲜知食物库：搜索、筛选和排序库存">
  <img src="./Resources/Stitch/screens/dc9f1dcecd32498391a2aeffcdbcfe90.png" width="170" alt="鲜知添加食物：拍摄或选择照片进行 AI 识别">
</p>
<p align="center">
  <img src="./Resources/Stitch/screens/6b67a6417f1c4d6bb3b6cda9ededab30.png" width="170" alt="鲜知食物详情：剩余时间、状态和操作建议">
  <img src="./Resources/Stitch/screens/8bd9203cbe3b4f1497298e32a535f103.png" width="170" alt="鲜知统计页：本月库存健康度和浪费报告">
</p>

## 核心能力

### 食物库存

- 首页展示“今天优先处理”：即将过期、今天到期和已经过期的食品。
- 食物库支持搜索、分类筛选、存放位置筛选和排序。
- 食品记录包含名称、分类、数量、单位、购买日期、开封日期、保质期、存放位置、营养成分、图片、备注和提醒开关。
- 食物详情支持编辑、标记已食用、标记已丢弃和删除。
- 所有记录使用 SwiftData 本地保存，不依赖账户、云同步或后端。

### AI 视觉识别

识别流程是：**拍摄/相册 → 图片归一化 → 视觉模型 → JSON 校验 → 字段回填 → 日期计算**。

模型必须返回系统使用的字段，并限制分类、单位和存放位置为枚举值：

```json
{
  "名称": "食品名称",
  "分类": "水果 | 蔬菜 | 肉蛋 | 饮品 | 剩菜 | 包装食品 | 冷冻食品 | 零食 | 其他",
  "数量": 1,
  "单位": "个 | 袋 | 罐 | 瓶 | 盒 | 克 | 千克 | 份",
  "存放位置": "冷藏室 | 冷冻室 | 常温区 | 台面 | 其他",
  "营养成分表": "识别到的文字",
  "保质期": 100,
  "包装文字": "包装和日期文字",
  "备注": "储存条件或不确定性",
  "AI建议": "一句保鲜建议"
}
```

`保质期` 是从添加日计算的天数。例如模型返回 `100`，系统会将添加日之后第 100 天作为到期日，而不是直接把 `100` 显示成日期。

### 自定义模型与回退

设置页支持配置自定义视觉模型：

- Provider 菜单：Mimo、Kimi、Gemini、其他。
- 填写 Provider URL 和 API Key。
- 拉取模型 ID，探测哪些模型支持视觉理解。
- 测试模型成功后保存；API Key 使用 Keychain 保存。
- 用户模型优先调用；自定义模型缺失或调用失败时，自动回退内置 Kimi 视觉路径。
- Gemini 使用原生 `generateContent` 请求，其他 Provider 使用 OpenAI-compatible `chat/completions` 请求。

### 到期状态与提醒

`FoodStatusCalculator` 是唯一的日期和状态计算入口，SwiftUI View 不直接实现业务规则。

| 状态 | 判断方式 |
| --- | --- |
| 新鲜 | 剩余保质期比例大于等于 60% |
| 关注 | 剩余保质期比例低于 60%，且高于 5% |
| 尽快 | 剩余保质期比例小于等于 5% |
| 今天到期 | 到期日是今天 |
| 已过期 | 到期日早于今天 |
| 已食用 / 已丢弃 | 完成状态优先，不再提醒 |

本地通知支持提前 3 天、提前 1 天、到期当天和过期后提醒，并保证同一食品每天最多一条通知。日期修改会取消旧提醒并重新安排；标记已食用或已丢弃会取消相关通知。

### 健康建议

内置健康建议中心，围绕日常食品管理提供可阅读的建议：

- 临期食品三步处理
- 冷藏区分层存放
- 看懂营养成分表
- 剩菜安全复热
- 冷冻分装减少浪费

这些内容用于日常管理和风险提示，不替代医生、营养师或食品安全机构的专业意见。

## 实现路径

<p align="center">
  <img src="./assets/readme/workflow.svg" width="100%" alt="鲜知实际实现路径：拍摄或选择照片，使用用户模型或内置 Kimi 识别，解析 JSON 并计算到期日，最后保存并安排本地提醒。">
</p>

## 技术架构

| 层级 | 当前实现 |
| --- | --- |
| UI | SwiftUI，iOS 17+ |
| 架构 | MVVM，业务状态由 ViewModel 管理 |
| 数据 | SwiftData，图片使用外部存储属性 |
| AI | Kimi Code 视觉路径 + 可配置 Mimo / Kimi / Gemini / 其他 Provider |
| 图片 | PhotosUI、系统相机、JPEG 归一化处理 |
| 通知 | UserNotifications 本地通知 |
| 本地化 | 简体中文、English、한국어、日本語 |
| 外观 | 系统默认、浅色、深色 |
| 动效 | SwiftUI 原生 Animation、减弱动态效果策略、启动页光泽过渡 |
| 测试 | XCTest，当前包含 19 个单元测试 |

项目目录按职责组织：

```text
Freshwise/
├── Models/       SwiftData 模型、枚举、AI Provider 数据结构
├── Views/        首页、库存、添加、详情、统计、设置、健康建议
├── ViewModels/   页面状态、识别回填、统计和设置逻辑
├── Services/     视觉 Provider、Kimi、通知和保鲜期限服务
├── Components/   卡片、状态标签、图片入口、进度和交互组件
├── Utilities/    主题、动效令牌、日期计算、图片处理、本地化
└── Resources/    本地化、Launch Background、Logo、Stitch 设计输出
```

## 快速开始

### 环境要求

- macOS + Xcode（支持 iOS 17 的版本）
- iOS 17+ 真机或模拟器
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) 2.44.0+

### 运行 App

```sh
brew install xcodegen
xcodegen generate
open Freshwise.xcodeproj
```

不配置 AI Key 也可以运行和手动录入食品；拍照识别需要继续完成下面的配置。

### 启用内置 Kimi 视觉识别

在项目根目录创建 `.env`，不要把它提交到版本库：

```dotenv
KIMI_CODE_API_KEY=your_api_key
KIMI_CODE_BASE_URL=https://api.kimi.com/coding/v1
KIMI_VISION_MODEL=kimi-2.5
```

生成本地构建配置：

```sh
SRCROOT="$PWD" sh Scripts/generate_secrets.sh
xcodegen generate
open Freshwise.xcodeproj
```

`Scripts/generate_secrets.sh` 会读取根目录 `.env` 或 `Freshwise/Models/.env`，并生成被 `.gitignore` 忽略的 `Freshwise/Resources/GeneratedSecrets.plist`。修改 `.env` 后需要重新执行脚本。

### 配置自定义 Provider

不需要修改源码或 `.env`。启动 App 后进入：

```text
我的 → 应用 → 自定义模型
```

填写 Provider URL 和 API Key，获取模型列表，完成视觉能力探测，选择模型并测试保存。自定义 API Key 写入系统 Keychain；清除自定义模型后会恢复内置 Kimi 回退路径。

### 运行测试

```sh
xcodebuild test \
  -project Freshwise.xcodeproj \
  -scheme Freshwise \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

如果本机没有 `iPhone 17 Pro`，将 destination 替换为已安装的 iOS 17+ 模拟器即可。

## 配置与安全边界

- App 当前没有后端、账户系统、订阅支付或云同步。
- 内置 Kimi API 配置适合本地开发和原型验证；发布版本不应把长期有效的 Provider Key 直接放进客户端。
- `GeneratedSecrets.plist`、`.env` 和 API Key 不应提交到公共仓库。
- 自定义 Provider 的 API Key 使用 Keychain 保存，但图片仍会按用户选择发送到对应 Provider。
- AI 的保鲜期限和健康建议仅作参考；请结合食品外观、气味、储存条件和包装说明判断。

## 设计资源

- [Logo SVG：新鲜循环与叶片](./Freshwise/Resources/Branding/freshwise-logo-01-fresh-cycle.svg)
- [2048×2048 透明 PNG Logo](./Freshwise/Resources/Branding/freshwise-logo-2048.png)
- [Logo 多背景展示页](./Freshwise/Resources/Branding/freshwise-logo-showcase.html)
- [Stitch 页面截图](./Resources/Stitch/screens/)
- [视觉设计系统](./Resources/Stitch/design-system.md)
- [UI 与动效执行计划](./plans/README.md)

## 当前边界

鲜知目前定位为本地优先的第一阶段产品：重点是记录、识别、判断和提醒这条闭环。账户设置、订阅、云同步、远程通知收件箱、营养数据库和更复杂的 Vision/VisionKit 日期识别扩展尚未纳入当前版本。

这份 README 只描述当前工程中已经存在的能力；未来功能会在实现并验证后再补充。
