# 005 — 打磨统计和健康建议的阅读节奏

- **Status**: DONE
- **Commit**: N/A（此工作目录不是 Git 仓库）
- **Severity**: MEDIUM
- **Category**: Missed opportunities；Cohesion & tokens；Accessibility
- **Estimated scope**: 4 个修改文件，约 210 行

## Problem

统计页的关键视觉指标直接静态绘制，健康分数和进度圆环之间没有状态关联：

```swift
// Freshwise/Views/StatisticsView.swift:52-72 — current
Circle()
    .trim(from: 0, to: CGFloat(score) / 100)
    .stroke(AppTheme.primary, style: StrokeStyle(lineWidth: 18, lineCap: .round))
    .rotationEffect(.degrees(-90))

VStack(spacing: 4) {
    Text("\(score)")
        .font(.system(size: 46, weight: .bold, design: .rounded))
        .monospacedDigit()
```

同页的四张指标卡和健康建议卡在层级、按压和阅读节奏上也和首页/库存不一致：`MetricCard` 是静态卡，健康建议卡是 `.plain` `NavigationLink`（`Freshwise/Views/HealthAdviceCenterView.swift:11-26`）。

## Target

统计页只在“首次进入”或健康分值真正变化时提供一次短暂的 `Reveal`，而不是每次滚动都动画：

- 圆环从 `trim = 0` 到目标值，`FreshwiseMotion.chartReveal`（300ms ease-out）；减弱动态时直接显示目标值。
- 分数文本保留 `.monospacedDigit()`，并在分数改变时用 iOS 17 `.contentTransition(.numericText())`。这就是 `Number ticker`，但仅作用于数字变化，不播放逐字/逐个字符的装饰性动画。
- 指标卡不使用逐张 `Stagger`。四个数据值是用于快速比较的仪表板；同时出现更利于扫读。
- “今日建议”与 compact cards 使用 002 的按压反馈；点击后依赖原生 `NavigationStack` 的方向感，不叠加自定义 page transition。
- 健康建议详情中三个信息段落保持静态；首屏 hero 可以用一次 8pt `Slide in + Fade in`（220ms ease-out）以建立层级，减弱动态时只淡入。其余内容不做 scroll reveal。

## Repo conventions to follow

- 继续由 `StatisticsViewModel.kitchenHealthScore(from:)` 计算分数，见 `Freshwise/ViewModels/StatisticsViewModel.swift:33-41`；View 不改变分数逻辑。
- 保留 `MetricCard` 的 `monospacedDigit`，见 `Freshwise/Components/MetricCard.swift:23-25`。
- 健康建议的语义和色调继续来自 `HealthAdvice`/`HealthAdviceTone`，见 `Freshwise/Views/HealthAdviceCenterView.swift:114-133`；不要在 View 增加临时色值。

## Steps

1. 把统计圆环抽为 `Freshwise/Components/HealthScoreRing.swift`，参数为 `score: Int`。内部持有一个 display value，只在 `.task(id: score)` / `.onChange(of: score)` 时从 0 或旧值过渡到新值，避免父视图重算时重播。使用 001 的令牌和 `@Environment(\.accessibilityReduceMotion)`。
2. 让 `HealthScoreRing` 内的 score `Text` 使用 `.contentTransition(.numericText())` 与 `.animation(FreshwiseMotion.stateChange, value: score)`；若 reduce motion 为 true，移除 numeric content transition，但保留 tabular digits。
3. 在 `StatisticsView` 用新组件替换内联 `Circle` 结构，保持现有 184pt 尺寸、18pt line width、`-90°` 起点、文案及卡片外观。
4. 将 `HealthAdviceCenterView` 的两个 `NavigationLink` 应用 002 的 `InteractiveCardStyle`；不要把 `MetricCard` 也变成可点组件，除非同步新增有真实目的的详情页。
5. 在 `HealthAdviceDetailView` 增加一个只执行一次的 hero 进入状态（初始 opacity 0；非 reduced-motion 时额外 offset y=8），使用 `FreshwiseMotion.layout`。将 `textSection`/`safetySection` 明确排除在动画外。
6. 在本地化资源为 screen reader 补充健康分数/建议卡的可访问性 label 与 value；检查英文、简中、韩语、日语都不截断。

## Boundaries

- 不要为每张统计卡添加延迟或 `Stagger`，也不要为圆环增加循环 pulse。
- 不要加入百分比翻页、3D、发光、渐变或“庆祝”效果。健康分低时尤其不应使用戏剧化动效。
- 不改变统计计算、健康建议文案或健康/医疗免责声明。

## Verification

- **Mechanical**：运行 `StatisticsViewModelTests`、全套 `xcodebuild test`，并确认 iOS 部署版本仍为 17+，`numericText()` 可用。
- **Feel check**：首次进入统计页，圆环在约 300ms 内完成；离开再返回且分数未变时不应每次重新播放。新增/标记食品导致分数改变时，数值连续更新但不显得像老虎机。
- **Accessibility check**：开启减弱动态时圆环立即就位，数值不滚动；VoiceOver 能读出“厨房健康分，XX，满分 100”。
- **Done when**：统计页传达“可扫描的健康状态”，健康建议传达“可阅读的内容”，而不是两个彼此竞争的动效舞台。
