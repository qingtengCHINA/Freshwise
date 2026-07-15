# 003 — 重做 AI 图片识别的就近菜单与状态反馈

- **Status**: DONE
- **Commit**: N/A（此工作目录不是 Git 仓库）
- **Severity**: HIGH
- **Category**: Purpose & frequency；Physicality & origin；Missed opportunities
- **Estimated scope**: 3 个修改文件，约 260 行

## Problem

拍照入口是产品最有价值且非高频的任务，但现在的菜单居中盖在扫描区，没有表达来源；它从 `.center` 缩放：

```swift
// Freshwise/Views/AddFoodView.swift:81-142 — current
return ZStack {
    Button {
        withAnimation(.spring(response: 0.24, dampingFraction: 0.88)) {
            showsImageSourceMenu.toggle()
        }
    } label: { /* scanner */ }

    if showsImageSourceMenu, viewModel.isProcessingImage == false {
        imageSourceMenu
            .transition(.scale(scale: 0.92, anchor: .center).combined(with: .opacity))
            .zIndex(2)
    }
}
```

`AddFoodViewModel` 有两个真实的处理阶段：`isPreparingImage` 与 `isAnalyzing`（`Freshwise/ViewModels/AddFoodViewModel.swift:26-42`），但 UI 只有两个彼此重复的 spinner（`AddFoodView.swift:115-126` 与 `:209-223`）。识别成功后字段直接被写入（`AddFoodViewModel.swift:105-136`），用户看不到哪些字段来自 AI、哪些仍需确认。

## Target

把这条路径设计成“点扫描区 → 就近来源菜单 → 系统相机/相册 → 图像预览和真实阶段反馈 → 字段回填并提示复核”。

- 菜单使用 `Origin-aware animation`：它在扫描区右下方展开，视觉锚点为扫描区右下角，而不是屏幕或卡片中心。
- 菜单入场为 `Scale in + Fade in`，初始 `scaleEffect(0.96, anchor: .bottomTrailing)`，不使用 `scale(0)`；`FreshwiseMotion.panel`，减弱动态时仅 `Fade in`。
- 从来源菜单到系统 picker 不加额外延时或过场。菜单先立即关闭，再展示系统 picker。
- 处理区只保留一个遮罩状态：`准备图片` 显示静态进度圈与“正在读取图片”；`AI 识别` 显示进度圈 + `symbolEffect(.pulse, options: .repeating)` 的扫描图标。减弱动态时移除 pulse，只保留 spinner 和文案。两者都不是虚假百分比。
- 返回结果后，扫描区用 `Crossfade` 将遮罩换成一个 18pt 高的“已识别，已填入 X 项，请核对”结果条；该条在首次结果出现时淡入，不自动消失。
- `营养成分表`、`保质期` 等未可靠识别的情况必须显示为“待确认”，不是成功状态。

## Repo conventions to follow

- 真实阶段来源于 `AddFoodViewModel.processingMessage`，保留它作为单一状态来源；不要新增第二份真假进度状态。
- 图片数据仍由 `ImageDataProcessor.normalizedJPEGData` 处理，`AddFoodView.handlePickedImage(_:)` 的异步保存和 Kimi 调用顺序不能改。
- 系统相机/相册继续由 `Freshwise/Components/ImagePicker.swift` 呈现；不要自建相机界面。
- 视觉颜色继续使用 `AppTheme.primary`、`surfaceHigh`、`card` 和 `outline`；错误颜色保持 `AppTheme.red`。

## Steps

1. 在 `AddFoodViewModel` 新增一个轻量、可测试的 `RecognitionPresentationState`（例如 `idle`、`preparing`、`analyzing`、`review`、`failed`），由现有 `beginImageImport`、`finishImageImport`、`analyzeImage`、`applyRecognition` 和 catch 分支维护。它只代表呈现，不复制 Kimi 业务数据。
2. 在 `AddFoodView` 用 `overlay(alignment: .bottomTrailing)` 放置 `imageSourceMenu`，菜单向上覆盖扫描区边缘，保留 16pt 边距，最大宽度 280pt；屏幕可用空间不足时改为 `.bottomLeading`，不要回退到底部 action sheet。
3. 将 `imageSourceMenu` 抽到 `Freshwise/Components/ImageSourceMenu.swift`。添加一个清晰的关闭按钮（`xmark`）和两项来源按钮；两项都有 `Press / Tap feedback`，关闭与选择立即生效。系统 picker 无动画改动。
4. 删除 `analyzingCard` 的重复进度视图。将单一处理视图限定在 scanner 内部，利用 `.transition(FreshwiseMotionPolicy.transition(.opacity, reduceMotion: reduceMotion))` 交替状态，避免同时出现两套 spinner。
5. 新增 `RecognitionReviewBanner`，仅在识别完成且无错误时出现。`AddFoodViewModel` 暴露从结果得出的 `recognizedFieldCount` 和 `needsManualReview`，而不是让 View 解析 Kimi 数据。文案使用 `AppLocalizer` 的新 key，并补齐中/英/韩/日四份本地化。
6. 若可用，为扫描图标添加 iOS 17 `symbolEffect(.pulse, options: .repeating)`，但仅限 `analyzing` 状态；离开该状态即停止。减弱动态时完全不使用该效果。
7. 添加 `AddFoodViewModelTests`：验证 `preparing → analyzing → review`、失败回到 `failed`，且 AI 有 shelf-life max days 时到期日仍以购买日期为基准。不要测试具体动画曲线。

## Boundaries

- 不要使用模态 sheet、confirmation dialog 或屏幕底部 action sheet 替换就近菜单。
- 不要承诺模型识别一定正确；结果条必须强调核对包装、外观、气味、储存条件。
- 不要让 AI 识别成功自动保存食品，也不要更改 Kimi 请求、JSON contract 或保质期计算规则。
- 不要使用 `repeatForever` 的虚线边框、扫光或无意义循环动效。

## Verification

- **Mechanical**：执行现有 `AddFoodViewModelTests` 和 `KimiVisionServiceTests`；确保 400/网络错误时仍显示可理解的失败消息且表单可继续编辑。
- **Feel check**：真机分别从相册和相机进入。菜单应紧贴扫描区出现，不覆盖主要表单；快速反复打开/关闭时始终从触发区域附近出现，不出现中心“弹窗”感。
- **Processing check**：用飞行模式或无效 key 触发失败，检查照片预览保留、错误不遮挡表单、可重新选择；用真实图片检查“读取图片”后才进入“正在上传识别”，且没有假进度。
- **Reduced motion**：开启后菜单和结果条仅透明度变化，扫描图标不脉冲。
- **Done when**：用户无需猜测当前处于选图、读取、上传、完成还是失败；结果回填有明确的复核提示。
