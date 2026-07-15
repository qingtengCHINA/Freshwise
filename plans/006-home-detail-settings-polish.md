# 006 — 收束首页、详情与设置页的视觉交互缺口

- **Status**: DONE
- **Commit**: N/A（此工作目录不是 Git 仓库）
- **Severity**: MEDIUM
- **Category**: Purpose & frequency；Physicality & origin；Missed opportunities
- **Estimated scope**: 6 个修改文件，约 260 行

## Problem

几个视觉和交互细节打断了整体完成度：

1. 首页右上角铃铛是空 action：

```swift
// Freshwise/Views/HomeView.swift:41-50 — current
Button {
} label: {
    Image(systemName: "bell.badge")
        .font(.system(size: 21, weight: .semibold))
        .frame(width: 42, height: 42)
}
```

2. 首页空状态和优先食品/最近添加之间缺少明确的主行动；视觉上像普通信息卡。
3. 食物详情页的 hero、状态卡、底部行动按钮具备重要的空间关系，但状态（已食用/丢弃）会直接 dismiss，没有完成反馈；`FoodDetailView.swift:234-257` 的按钮也无按压缩放。
4. 设置页是高频工具页面，适合保持静态与原生，却有很多 `.plain` 行和无明确点击目的的“账户设置/订阅”行。用户会感觉这些项目可用但没有内容。

## Target

建立“首页可行动、详情可确认、设置静态可靠”的节奏。

- 首页铃铛必须有真实目的：打开一个本地“提醒概览”页面，或在该页面尚未实现前移除按钮。禁止保留空点击。
- 首页空状态的主按钮为“添加食品”，它切换到添加 Tab（不加入自定义过场）。空状态卡仅给该按钮 `Press / Tap feedback`。
- 食物详情的“已食用/丢弃”采用系统 alert 二次确认，确认后立即触发数据写入和导航 dismiss；不在高频操作中加入慢庆祝动效。若保留成功反馈，只能是详情 hero 里 <=180ms 的绿色/红色 `Crossfade`，且需要确认后再 dismiss，不能阻塞。
- 设置页维持几乎无运动：系统 menu、confirmation dialog 和链接使用原生转场；自定义行只保留 002 的 140ms 按压 opacity。账户/订阅尚未实现时用禁用态与“即将推出”辅助文字，或者移除 chevron，不能假装可导航。

## Repo conventions to follow

- 根 Tab 状态已经是 `@SceneStorage("selectedRootTab")`，见 `Freshwise/Views/RootTabView.swift:4-49`。如果要从首页切换到添加页，抽出可绑定的根 tab 选择，而不是依赖通知或重新创建整个 TabView。
- 本地通知授权已有 `SettingsViewModel`，见 `Freshwise/Views/SettingsView.swift:79-84`；提醒概览不能伪造系统通知历史，可先展示“需要处理的食品”而不是已发送通知清单。
- 数据完成状态必须继续通过 `FoodDetailViewModel.markConsumed` / `.markDiscarded`，见 `Freshwise/ViewModels/FoodDetailViewModel.swift:11-27`；不在 View 重写 SwiftData 与通知取消逻辑。

## Steps

1. 先做产品选择：实现 `ReminderOverviewView`（显示 `FoodStatusCalculator` 得出的 soon/today/expired 食品）并连接首页铃铛，或删除铃铛。执行模型不可保留空 handler。若实现该页，复用 `FoodCard` 与 `FoodStatusCalculator`，不要创建另一套提醒数据模型。
2. 将根 tab 的选择值从 `RootTabView` 私有状态以 `Binding` 注入首页，或通过一个轻量环境路由器暴露；让空状态“添加食品”切到 `.add`。不要给此导航加自定义动画。
3. 抽取 `EmptyStateCard` 组件，替换 `HomeView.emptyCard`。它支持可选主操作；“今天没有紧急食品”不需要按钮，“还没有库存”需要“添加食品”。保持卡片静态、文字有足够对比度。
4. 在 `FoodDetailView` 为丢弃、已食用和 toolbar 删除添加不同的系统 confirmation alert。删除危险性最高，必须确认。确认 action 仍调用现有 ViewModel，成功后 dismiss。应用 002 的按压样式，不为系统 alert 加自定义动画。
5. 审查 `SettingsView.accountSection`：未实现的账户设置和订阅不展示右 chevron；若保留行，设为不可点击并显示本地/即将推出。链接、通知授权、删除数据保留当前原生触发方式。
6. 对首页 hero 空状态、详情 hero、设置 section card 只做视觉整理：统一 16/18/22 圆角的使用场景、图标尺寸和描边不透明度。遵循 `Resources/Stitch/design-system.md:131-155` 的 4pt 间距规则、低对比描边与无重阴影原则。
7. 补齐新增文案的四语本地化；调整动态字体和最大内容尺寸下的断行，确保主操作不会被截断。

## Boundaries

- 不新增远程账户、订阅支付、后端、通知收件箱或新的 AI 功能；提醒概览只展示已有本地食品数据。
- 不让首页列表在每次打开时 `Stagger`；用户会频繁访问首页。
- 不为安全确认使用长按确认或 2 秒进度条，本 App 现有 destructive action 使用系统 alert 更符合 iOS 预期。
- 不更改食品状态规则、通知调度、Kimi 模型或 SwiftData schema。

## Verification

- **Mechanical**：运行全量测试；补充 `FoodDetailViewModelTests` 覆盖删除/标记后的状态语义，补充首页路由的 UI smoke test（若项目已有 UI test target 再加入，否则手工验证）。
- **Interaction check**：点铃铛必须打开真实内容或按钮不存在；空库存下点击添加可到达添加 Tab；误触丢弃/删除时先看到正确中文确认，再确认后返回上一页且通知被取消。
- **Visual check**：分别在浅色/深色、中文/英文、最大字体尺寸检查首页、详情、设置；没有假 chevron、空点击或文本压缩。
- **Done when**：每个看起来可点击的元素都有一个真实目的，危险动作需要确认，首页给首次用户一条明确的下一步。
