import SwiftData
import SwiftUI
import UIKit

struct AddFoodView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewModel = AddFoodViewModel()
    @State private var showsImageSourceMenu = false
    @State private var imagePickerSource: ImagePickerSource?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header

                photoScanner(viewModel: viewModel)

                if viewModel.didCompleteRecognition {
                    RecognitionReviewBanner(
                        fieldCount: viewModel.recognizedFieldCount,
                        needsManualReview: viewModel.needsManualReview
                    )
                        .transition(FreshwiseMotionPolicy.transition(.opacity, reduceMotion: reduceMotion))
                }

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(AppTypography.footnoteEmphasized)
                        .foregroundStyle(AppTheme.red)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(AppTheme.redSoft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                quickTemplates(viewModel: viewModel)

                mainFields(viewModel: viewModel)

                suggestionSection(viewModel: viewModel)

                detailFields(viewModel: viewModel)

                Button {
                    Task { await viewModel.save(modelContext: modelContext) }
                } label: {
                    Label(AppLocalizer.string("保存食品"), systemImage: "checkmark.circle.fill")
                        .font(AppTypography.button)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .foregroundStyle(Color.white)
                        .background(viewModel.canSave ? AppTheme.primary : AppTheme.outline, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .disabled(!viewModel.canSave)
                .padding(.top, 2)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, AppLayout.tabBarContentPadding)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .sheet(item: $imagePickerSource) { source in
            ImagePicker(source: source) { image in
                Task { await handlePickedImage(image) }
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(AppLocalizer.string("添加食物"))
                    .font(AppTypography.screenTitle)
                    .foregroundStyle(AppTheme.text)
                Text(AppLocalizer.string("拍照识别包装、日期和营养信息"))
                    .font(AppTypography.secondary)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer()
        }
    }

    private func photoScanner(viewModel: AddFoodViewModel) -> some View {
        @Bindable var viewModel = viewModel

        return ZStack(alignment: .bottomTrailing) {
            Button {
                withAnimation(reduceMotion ? FreshwiseMotion.reducedStateChange : FreshwiseMotion.panel) {
                    showsImageSourceMenu.toggle()
                }
            } label: {
                ZStack {
                    if let data = viewModel.imageData, let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 220)
                            .frame(maxWidth: .infinity)
                            .clipped()
                    } else {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(AppTheme.surfaceHigh)
                            .frame(height: 220)

                        VStack(spacing: 10) {
                            Image(systemName: "document.viewfinder.fill")
                                .font(.system(size: 36, weight: .semibold))
                                .foregroundStyle(AppTheme.primary)
                                .symbolEffect(.pulse, options: .repeating, isActive: viewModel.isAnalyzing && !reduceMotion)
                            Text(AppLocalizer.string("拍摄或选择食品照片"))
                                .font(AppTypography.bodyEmphasized)
                                .foregroundStyle(AppTheme.text)
                            Text(AppLocalizer.string("识别名称、分类、数量、保质期和营养信息"))
                                .font(AppTypography.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                    }

                    scannerFrame

                    if let message = viewModel.processingMessage {
                        VStack(spacing: 12) {
                            ProgressView()
                                .controlSize(.large)
                                .tint(.white)
                            Text(message)
                                .font(AppTypography.secondaryEmphasized)
                                .foregroundStyle(Color.white)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.48))
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
                }
            }
            .buttonStyle(InteractiveCardStyle())
            .disabled(viewModel.isProcessingImage)

            if showsImageSourceMenu, viewModel.isProcessingImage == false {
                ImageSourceMenu(
                    onSelect: { source in
                        withAnimation(reduceMotion ? FreshwiseMotion.reducedStateChange : FreshwiseMotion.panel) {
                            showsImageSourceMenu = false
                        }
                        imagePickerSource = source
                    },
                    onDismiss: {
                        withAnimation(reduceMotion ? FreshwiseMotion.reducedStateChange : FreshwiseMotion.panel) {
                            showsImageSourceMenu = false
                        }
                    }
                )
                    .padding(12)
                    .transition(FreshwiseMotionPolicy.transition(
                        .scale(scale: 0.96, anchor: .bottomTrailing).combined(with: .opacity),
                        reduceMotion: reduceMotion
                    ))
                    .zIndex(2)
            }
        }
    }

    private func handlePickedImage(_ image: UIImage) async {
        viewModel.beginImageImport()
        let data = ImageDataProcessor.normalizedJPEGData(from: image)
        viewModel.setImageData(data.isEmpty ? image.jpegData(compressionQuality: 0.82) : data)
        viewModel.finishImageImport()
        await viewModel.analyzeImage()
    }

    private var scannerFrame: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .stroke(AppTheme.primary.opacity(0.55), style: StrokeStyle(lineWidth: 2, dash: [10, 8]))
            .padding(24)
            .allowsHitTesting(false)
    }


    private func quickTemplates(viewModel: AddFoodViewModel) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "快捷模板")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(QuickFoodTemplate.defaults) { template in
                        Button {
                            viewModel.applyTemplate(template)
                        } label: {
                                Text(AppLocalizer.string(template.title))
                                    .font(AppTypography.footnoteEmphasized)
                                    .padding(.horizontal, 14)
                                .frame(minHeight: 44)
                                .foregroundStyle(AppTheme.primary)
                                .background(AppTheme.card, in: Capsule())
                                .overlay {
                                    Capsule().stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
                                }
                        }
                        .buttonStyle(InteractiveCardStyle())
                    }
                }
            }
        }
    }

    private func mainFields(viewModel: AddFoodViewModel) -> some View {
        @Bindable var viewModel = viewModel

        return VStack(spacing: 0) {
            formRow("名称") {
                TextField(AppLocalizer.string("例：新疆阿克苏苹果"), text: $viewModel.name)
                    .multilineTextAlignment(.trailing)
            }

            Divider()
            pickerRow("分类", selection: $viewModel.category, values: FoodCategory.allCases) { $0.rawValue }

            Divider()
            HStack {
                Text(AppLocalizer.string("数量"))
                    .foregroundStyle(AppTheme.secondaryText)
                Spacer()
                TextField("1", text: $viewModel.quantityText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 80)
                Picker(AppLocalizer.string("单位"), selection: $viewModel.unit) {
                    ForEach(FoodUnit.allCases) { unit in
                        Text(AppLocalizer.string(unit.rawValue)).tag(unit)
                    }
                }
                .pickerStyle(.menu)
            }
            .padding(.vertical, 13)

            Divider()
            pickerRow("存放位置", selection: $viewModel.storageLocation, values: StorageLocation.allCases) { $0.rawValue }
        }
        .padding(.horizontal, 12)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
        }
    }

    private func suggestionSection(viewModel: AddFoodViewModel) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if let advice = viewModel.localShelfLifeAdvice {
                AdviceCard(title: AppLocalizer.format("建议保鲜期限格式", advice.displayText), bodyText: advice.reason, systemImage: "leaf.fill")
                Button(AppLocalizer.string("应用这个期限")) {
                    viewModel.applyLocalAdvice()
                }
                .font(AppTypography.footnoteEmphasized)
                .frame(minHeight: 44, alignment: .leading)
                .foregroundStyle(AppTheme.primary)
            } else if !viewModel.aiSummary.isEmpty {
                AdviceCard(title: "AI 识别建议", bodyText: viewModel.aiSummary)
            } else {
                AdviceCard(title: "保鲜判断提示", bodyText: "建议保鲜期限会结合本地规则和内置 AI 视觉识别结果生成。")
            }
        }
    }

    private func detailFields(viewModel: AddFoodViewModel) -> some View {
        @Bindable var viewModel = viewModel

        return VStack(spacing: 0) {
            DatePicker(AppLocalizer.string("购买日期"), selection: $viewModel.purchaseDate, displayedComponents: .date)
                .padding(.vertical, 13)

            Divider()
            Toggle(AppLocalizer.string("是否已开封"), isOn: $viewModel.isOpened)
                .padding(.vertical, 13)
                .onChange(of: viewModel.isOpened) { _, newValue in
                    viewModel.hasOpenedDate = newValue
                }

            if viewModel.isOpened {
                Divider()
                DatePicker(AppLocalizer.string("开封日期"), selection: $viewModel.openedDate, displayedComponents: .date)
                    .padding(.vertical, 13)
            }

            Divider()
            DatePicker(AppLocalizer.string("保质期"), selection: $viewModel.expirationDate, displayedComponents: .date)
                .padding(.vertical, 13)

            Divider()
            Toggle(AppLocalizer.string("到期提醒"), isOn: $viewModel.reminderEnabled)
                .padding(.vertical, 13)

            Divider()
            VStack(alignment: .leading, spacing: 8) {
                Text(AppLocalizer.string("营养成分表"))
                    .foregroundStyle(AppTheme.secondaryText)
                TextEditor(text: $viewModel.nutritionText)
                    .frame(minHeight: 76)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(.vertical, 13)

            Divider()
            VStack(alignment: .leading, spacing: 8) {
                Text(AppLocalizer.string("备注"))
                    .foregroundStyle(AppTheme.secondaryText)
                TextEditor(text: $viewModel.notes)
                    .frame(minHeight: 70)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(.vertical, 13)
        }
        .font(AppTypography.body)
        .padding(.horizontal, 12)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
        }
    }

    private func formRow<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack {
            Text(AppLocalizer.string(title))
                .foregroundStyle(AppTheme.secondaryText)
            Spacer()
            content()
        }
        .font(AppTypography.body)
        .padding(.vertical, 13)
    }

    private func pickerRow<Value: Hashable & Identifiable>(
        _ title: String,
        selection: Binding<Value>,
        values: [Value],
        label: @escaping (Value) -> String
    ) -> some View {
        HStack {
            Text(AppLocalizer.string(title))
                .foregroundStyle(AppTheme.secondaryText)
            Spacer()
            Picker(AppLocalizer.string(title), selection: selection) {
                ForEach(values) { value in
                    Text(AppLocalizer.string(label(value))).tag(value)
                }
            }
            .pickerStyle(.menu)
            .tint(AppTheme.primary)
        }
        .font(AppTypography.body)
        .padding(.vertical, 13)
    }
}
