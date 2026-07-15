# 004 — 让库存筛选与保鲜状态变化保持稳定

- **Status**: DONE
- **Commit**: N/A（此工作目录不是 Git 仓库）
- **Severity**: MEDIUM
- **Category**: Purpose & frequency；Performance；Interruptibility
- **Estimated scope**: 4 个修改文件，约 180 行

## Problem

库存页中的状态和位置 chip 会瞬间切换填色，筛选后的列表也直接替换：

```swift
// Freshwise/Views/InventoryView.swift:104-118 — current
private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
    Button(action: action) {
        Text(AppLocalizer.string(title))
            .font(.system(size: 14, weight: .semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .foregroundStyle(isSelected ? Color.white : AppTheme.secondaryText)
            .background(isSelected ? AppTheme.primary : AppTheme.card, in: Capsule())
    }
    .buttonStyle(.plain)
}
```

与此同时，搜索框由用户逐字输入（`InventoryView.swift:60`）。若把筛选结果的动画笼统绑定到 `filteredFoods` 或整页，会让高频搜索变慢、产生列表闪烁。`FreshnessProgressBar` 也直接设置宽度：

```swift
// Freshwise/Components/FreshnessProgressBar.swift:13-15 — current
Capsule()
    .fill(snapshot.status.foregroundColor)
    .frame(width: proxy.size.width * max(0.08, 1 - snapshot.progress))
```

## Target

- chip 选择是 `Press / Tap feedback + Layout animation`：填色/描边/前景色用 `FreshwiseMotion.stateChange`（180ms ease-out），按压使用 001/002 的 140ms 缩放。
- 只在用户点状态/位置 chip 或排序菜单后对库存内容做 220ms 的 `Layout animation`；搜索输入和清空搜索必须即时，无逐行入场、无 `Stagger`。
- 进度条只在食品日期、状态或详情数据真正变化时以 220ms `ease-in-out` 改变填充宽度；从无进度到有进度时淡入。不要每次行重绘都重新播放。
- 信息密集的食品卡不进行自动卡片入场或滑动删除动效。用户每天扫很多次库存，稳定比炫技重要。

## Repo conventions to follow

- 状态计算继续完全由 `FoodStatusCalculator.snapshot(for:)` 提供，见 `Freshwise/Components/FoodCard.swift:7-9`；View 不重新计算期限逻辑。
- 筛选/排序状态继续归 `InventoryViewModel` 管理，见 `Freshwise/ViewModels/InventoryViewModel.swift:14-49`。
- 使用 001 的 `FreshwiseMotion.stateChange` 与 `.layout`；不添加全局 `.animation`。

## Steps

1. 修改 `InventoryViewModel`，提供明确的 `selectStatus(_:)`、`selectStorage(_:)` 和 `setSortOption(_:)` 方法；这些方法只改状态。保留 `searchText` 直接绑定，不为它套动画。
2. 在 `InventoryView.filterChip` 中，将 action 包在 `withAnimation(FreshwiseMotion.stateChange)` 内；chip 采用 002 的通用按压样式。颜色和描边使用显式 `.animation(FreshwiseMotion.stateChange, value: isSelected)`，不动画 padding、宽度或 `ScrollView` offset。
3. 在显示 `LazyVStack` 的局部容器，针对一个由 `statusFilter + storageFilter + sortOption` 构成的 `filterRevision` 使用 `transaction`：chip/menu 导致的 revision 用 `FreshwiseMotion.layout`，`searchText` 变化时 `transaction.animation = nil`。不得以 `filteredFoods` 数组本身作为 animation value。
4. 重构 `FreshnessProgressBar`：把 `max(0.08, 1 - snapshot.progress)` 抽成命名的 `displayProgress`；填充宽度只带 `.animation(reduceMotion ? .easeOut(duration: 0.12) : FreshwiseMotion.layout, value: displayProgress)`。颜色可随 status 做同一时长淡变，减弱动态时允许颜色变、取消宽度 tween。
5. 在 `FoodCard` 和 `FoodDetailView.statusPanel` 使用同一个进度条实现，避免两个页面手感不一致。
6. 在 `InventoryViewModelTests` 中添加：选择/清除状态和位置筛选、搜索后不改变排序语义、多个筛选组合返回正确食品。动效只能做 UI 手工验证。

## Boundaries

- 不要对文本输入、搜索结果、键盘出现/收起或 Tab 切换加入任何自定义动画。
- 不要对 `LazyVStack` 中每一行加 `transition`；这会在快速筛选时产生 jank 与可读性问题。
- 不要动画 `frame(height:)`、`padding`、`GridItem` 或列表滚动位置。
- 不实现手势删除或拖拽排序；这是一份状态转换计划，不改变库存交互模型。

## Verification

- **Mechanical**：运行 `InventoryViewModelTests` 以及全套测试；用 `rg -n "animation\\(" Freshwise/Views/InventoryView.swift Freshwise/Components/FreshnessProgressBar.swift` 检查每条动画都有明确 `value:`。
- **Feel check**：真机连续切换“快到期 / 冷藏室 / 到期优先”，chip 应立即响应，列表只做轻微、有方向感的重排；连续搜索 10 个字符时列表应像无动效一样直接更新。
- **Slow check**：用 Xcode 的 Slow Animations 模式检查进度条不会在普通视图刷新时重新从头播放，也没有卡片重叠或跳位。
- **Done when**：筛选可感知但不拖慢扫描；保鲜值变化能被看见，但库存列表在输入与滚动中保持稳定。
