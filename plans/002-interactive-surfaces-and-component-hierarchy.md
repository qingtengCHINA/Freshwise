# 002 — 统一可点击表面与卡片层级

- **Status**: DONE
- **Commit**: N/A（此工作目录不是 Git 仓库）
- **Severity**: HIGH
- **Category**: Physicality & origin；Cohesion & tokens
- **Estimated scope**: 4 个新增/修改文件，约 240 行

## Problem

应用大量使用 `.buttonStyle(.plain)`，因此去掉了系统按压反馈，却没有补上任何 `Press / Tap feedback`。例如：

```swift
// Freshwise/Views/HomeView.swift:79-86 — current
ForEach(priorityFoods.prefix(5)) { food in
    NavigationLink {
        FoodDetailView(food: food)
    } label: {
        FoodCard(food: food)
    }
    .buttonStyle(.plain)
}
```

同一问题也在 `Freshwise/Views/InventoryView.swift:37-45`、`Freshwise/Views/HealthAdviceCenterView.swift:11-16` 和 `:18-26` 出现。`FoodCard`、`MetricCard`、健康建议卡和信息卡又分别重复圆角、边框、填充规则，导致“结构卡片”和“可点击卡片”没有清晰层级。

## Target

新增两个独立组件：静态 `AppCard` 容器和可点击 `InteractiveCardStyle`。按压只做 `scaleEffect(0.97)` 和轻微不透明度变化，时长 `0.14s ease-out`；不使用弹跳。所有卡片按压在抬手后即时恢复，且不会改变布局。

```swift
// Freshwise/Components/InteractiveSurfaceStyle.swift — target
struct InteractiveCardStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.94 : 1)
            .animation(FreshwiseMotion.press, value: configuration.isPressed)
    }
}

struct AppCard<Content: View>: View {
    let cornerRadius: CGFloat
    @ViewBuilder let content: Content

    init(cornerRadius: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
            }
    }
}
```

名称术语：按压为 `Press / Tap feedback`；卡片从列表到详情的导航继续由系统 `NavigationStack` 完成，暂不伪造 `Shared element transition`。

## Repo conventions to follow

- 延续 `Freshwise/Components/FoodCard.swift` 的小组件文件粒度；组件内继续引用 `AppTheme`，不写固定色值。
- 延续 `Freshwise/Views/FoodDetailView.swift:260-283` 中的 `ButtonStyle` 写法，但不要把页面私有的 `PrimaryActionStyle` 直接挪作通用卡片样式。
- 卡片静态层级遵循 `Resources/Stitch/design-system.md:140-147`：静态卡无阴影，以 tonal layer 和低对比描边建立层级；仅浮层使用柔和阴影。

## Steps

1. 新增 `Freshwise/Components/InteractiveSurfaceStyle.swift`，实现上述 `InteractiveCardStyle` 与 `AppCard`。允许 `AppCard` 接收明确的 `surface`/`border` 参数，以支持健康建议的色调边框；默认值必须保持现有白卡/描边外观。
2. 将 `HomeView` 的优先食品、最近添加卡和 `InventoryView` 的食品行改为 `.buttonStyle(InteractiveCardStyle())`。不要给滚动容器、整个 `LazyVStack` 或搜索结果设置动画。
3. 将 `HealthAdviceCenterView` 的 featured 与 compact `NavigationLink` 改用同一 `InteractiveCardStyle`。`HealthAdviceDetailView` 中的阅读内容是静态，不添加按压样式。
4. 将 `FoodCard.swift`、`MetricCard.swift`、`AdviceCard.swift` 中重复的白卡 + 描边包装收束到 `AppCard`，但状态色 `MetricCard` 保持现有填色；不要为了抽象改动任何文案、布局尺寸或数据计算。
5. 为 `Freshwise/Views/FoodDetailView.swift:234-257` 的底部“丢弃 / 已食用”按钮补上与现有颜色相同的 `scaleEffect(0.97)` 按压反馈，使用 `FreshwiseMotion.press`，不改变其 destructive semantics。

## Boundaries

- 不要添加 hover 状态；这是 iPhone 优先应用。
- 不要为高频筛选 chip、保存按钮以外的文字行或系统表单行增加放大的 tap 动效。
- 不要把卡片做成悬浮阴影风格，也不要加入玻璃、渐变、发光或动画背景。
- 禁止通过修改 `frame`、padding、corner radius 来产生按压效果。

## Verification

- **Mechanical**：同 001 的 XcodeGen + 测试命令；并运行 `rg -n "buttonStyle\\(\\.plain\\)" Freshwise/Views`，仅保留有意不需触觉反馈的系统样式项目，并在代码旁留简短注释。
- **Feel check**：在真机连续轻点首页优先卡、库存食品行、健康建议卡和底部操作按钮。按下应立即有 3% 缩小和轻微变暗；快速连点不应残影、跳位或延迟导航。
- **Reduced motion**：开启后按压不缩放，但仍有 6% opacity 变化，操作可感知。
- **Done when**：所有用户可点击的自定义卡片都有一致的 140ms 反馈；静态数据卡与可点卡视觉层级可区分，但视觉语言一致。
