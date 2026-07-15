# 鲜知 UI 与动效执行计划

审计日期：2026-07-12。此目录只包含实施说明；应用源码尚未因本次审计而修改。

## 产品动效方向

鲜知是一个高频、信息密集的家庭食品管理工具。动效的职责只能是确认操作、维持空间连续性、解释 AI 处理状态和软化少量状态变化。它不应变成装饰性展示：库存搜索、输入、日期选择与底部 Tab 切换保持原生或即时。

术语统一使用：`Press / Tap feedback`、`Layout animation`、`Origin-aware animation`、`Reveal`、`Number ticker`、`Stagger`、`Reduced motion`。这些术语的定义以本次审计使用的 animation-vocabulary 技能词表为准。

| # | 计划 | 严重性 | 状态 | 推荐顺序 | 依赖 |
| --- | --- | --- | --- | --- | --- |
| 001 | 建立 SwiftUI 动效令牌与无障碍基线 | HIGH | DONE | 1 | 无 |
| 002 | 统一可点击表面与卡片层级 | HIGH | DONE | 2 | 001 |
| 003 | 重做 AI 图片识别的就近菜单与状态反馈 | HIGH | DONE | 3 | 001、002 |
| 004 | 让库存筛选与保鲜状态变化保持稳定 | MEDIUM | DONE | 4 | 001、002 |
| 005 | 打磨统计和健康建议的阅读节奏 | MEDIUM | DONE | 5 | 001、002 |
| 006 | 收束首页、详情与设置页的视觉交互缺口 | MEDIUM | DONE | 6 | 001、002 |

## 执行原则

1. 每完成一个计划都在真机上检查；模拟器只验证布局和基础行为。
2. 所有自定义位移动效均读取 `@Environment(\\.accessibilityReduceMotion)`；开启“减弱动态效果”时保留不透明度/颜色反馈，去掉平移、缩放、旋转与持续循环。
3. 不为 `TextField` 输入、搜索结果逐字变化、系统 `Picker`、系统 `DatePicker`、底部 `TabView` 或键盘触发的操作添加自定义动画。
4. 不引入第三方动效库。目标平台 iOS 17+，使用 SwiftUI 的 `Animation`、`Transaction`、`contentTransition` 和 `symbolEffect` 即可。
5. 任意动态状态只动画 `opacity`、`scaleEffect`、`offset`、`trim` 或颜色；禁止以 `frame` 高度/宽度、padding 或布局约束逐帧驱动动效。

## 审计结论

当前的唯一显式动画在 `Freshwise/Views/AddFoodView.swift:83-85` 与 `:139`：其菜单从中心缩放，和触发区没有空间联系，也没有减弱动态分支。其余绝大多数可点击卡片通过 `.buttonStyle(.plain)` 去除了系统高亮，但没有补回按压反馈。统计圆环、保鲜条、AI 结果、筛选结果和健康建议均直接切换，形成“点击有反应、状态却瞬间跳变”的不一致感。

不建议加入：自动漂浮、循环光晕、首页卡片逐项入场、滚动视差、全局页面转场、庆祝彩屑。这些会干扰食品状态扫描，且使用频率过高。
