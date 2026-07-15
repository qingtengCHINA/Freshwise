# 001 — 建立 SwiftUI 动效令牌与无障碍基线

- **Status**: DONE
- **Commit**: N/A（此工作目录不是 Git 仓库）
- **Severity**: HIGH
- **Category**: Cohesion & tokens；Accessibility
- **Estimated scope**: 3 个新增/修改文件，约 180 行

## Problem

动效参数目前散落在单个 View 中，且没有减弱动态支持。唯一明确的动效直接写在 `Freshwise/Views/AddFoodView.swift:83-85`：

```swift
withAnimation(.spring(response: 0.24, dampingFraction: 0.88)) {
    showsImageSourceMenu.toggle()
}
```

菜单入场也没有为 `accessibilityReduceMotion` 分支：

```swift
// Freshwise/Views/AddFoodView.swift:137-140 — current
if showsImageSourceMenu, viewModel.isProcessingImage == false {
    imageSourceMenu
        .transition(.scale(scale: 0.92, anchor: .center).combined(with: .opacity))
        .zIndex(2)
}
```

这会让每个后续动效各自选择节奏。更重要的是，iOS 的“减弱动态效果”没有被读取，位移/缩放将无法被关闭。

## Target

建立一个唯一的 SwiftUI 动效语义表：快速按压、短暂状态变化、内容布局变化、面板出现和罕见的数据可视化。令牌基于强 `ease-out`、强 `ease-in-out` 以及克制弹簧的精神，但落实为 iOS 17 可编译的 `Animation` 值：

```swift
// Freshwise/Utilities/FreshwiseMotion.swift — target
import SwiftUI

enum FreshwiseMotion {
    static let press = Animation.easeOut(duration: 0.14)
    static let stateChange = Animation.easeOut(duration: 0.18)
    static let layout = Animation.easeInOut(duration: 0.22)
    static let panel = Animation.spring(response: 0.28, dampingFraction: 0.86)
    static let chartReveal = Animation.easeOut(duration: 0.30)
}

enum FreshwiseMotionPolicy {
    static func transition(
        _ animated: AnyTransition,
        reduceMotion: Bool
    ) -> AnyTransition {
        reduceMotion ? .opacity : animated
    }
}
```

使用处必须读取：

```swift
@Environment(\.accessibilityReduceMotion) private var reduceMotion
```

减弱动态效果开启时，交互状态不得做平移、缩放、旋转、`symbolEffect(.pulse)` 或连续动画；只能用 `opacity`、填充颜色和系统控件的原生反馈。不要创建常驻的 `repeatForever` 动画。

## Repo conventions to follow

- 颜色令牌集中在 `Freshwise/Utilities/AppTheme.swift:4-19`，新增的 `FreshwiseMotion.swift` 放在同一目录，采用相同的 `enum` 静态属性风格。
- 状态已使用 SwiftUI 原生环境和属性包装器，例如 `Freshwise/Views/FreshwiseApp.swift:8-9` 的 `@AppStorage`；无障碍也应直接使用 SwiftUI 环境，不增加全局单例。
- 当前项目没有第三方 UI/动效依赖，禁止引入。

## Steps

1. 新增 `Freshwise/Utilities/FreshwiseMotion.swift`，逐字建立上述五个令牌与 `FreshwiseMotionPolicy.transition`。不要用超过 `0.30s` 的普通 UI 动效。
2. 在 `Freshwise/Views/AddFoodView.swift` 添加 `@Environment(\.accessibilityReduceMotion)`；把现有匿名 spring 替换为 `FreshwiseMotion.panel`，并通过 `withAnimation(reduceMotion ? .easeOut(duration: 0.12) : FreshwiseMotion.panel)` 驱动布尔值。
3. 将现有菜单 transition 改成后续 003 计划要求的 anchor-aware transition；调用 `FreshwiseMotionPolicy.transition`，保证减弱动态时只淡入淡出。
4. 在每个后续计划新增 `withAnimation`、`.animation`、`.contentTransition` 或 `.symbolEffect` 的位置，均从 `FreshwiseMotion` 取值，不允许重新手写持续时间。
5. 新增 `FreshwiseTests/FreshwiseMotionPolicyTests.swift` 只测试减弱动态时策略返回可用 transition 的选择逻辑；不尝试对 SwiftUI 像素动画做脆弱的单元测试。

## Boundaries

- 不要给 `TabView`、`NavigationStack` push/pop、`TextField`、搜索输入、`Picker`、`DatePicker`、键盘触发的提交增加自定义动画。
- 不要用 `Task.sleep` 伪造加载过程，也不要给 AI 识别提供假百分比。
- 不要把所有 View 的 `.animation` 挂在根节点；所有动画必须绑定到一个明确状态值。

## Verification

- **Mechanical**：`xcodegen generate` 后运行 `xcodebuild test -project Freshwise.xcodeproj -scheme Freshwise -destination 'platform=iOS Simulator,name=iPhone 17 Pro'`，预期所有测试通过。
- **Feel check**：在真实设备“设置 > 辅助功能 > 动态效果 > 减弱动态效果”依次关闭与开启。关闭时面板、卡片按压和图表可以有小幅变化；开启时只保留淡入淡出/颜色变化，界面不应位移或缩放。
- **Done when**：工程中除 `FreshwiseMotion.swift` 外不再出现直接硬编码的 `spring(response:)`、`.easeInOut(duration:)` 或 `.easeOut(duration:)`；`rg -n "withAnimation|\\.animation\\(" Freshwise` 的每个结果都能指向一个明确的状态和令牌。
