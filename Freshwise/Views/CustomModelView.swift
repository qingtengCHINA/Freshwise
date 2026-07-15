import SwiftUI

struct CustomModelView: View {
    @State private var viewModel = CustomModelViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                explanation
                providerSection
                connectionSection

                if viewModel.models.isEmpty == false {
                    modelSection
                }

                if let statusMessage = viewModel.statusMessage {
                    statusMessageView(statusMessage, isError: false)
                }
                if let errorMessage = viewModel.errorMessage {
                    statusMessageView(errorMessage, isError: true)
                }

                actions
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, AppLayout.tabBarContentPadding)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle(AppLocalizer.string("自定义模型"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var explanation: some View {
        AppCard(surface: AppTheme.primarySoft.opacity(0.38), border: AppTheme.primary.opacity(0.25)) {
            VStack(alignment: .leading, spacing: 8) {
                Label(AppLocalizer.string("自定义模型优先"), systemImage: "slider.horizontal.3")
                    .font(AppTypography.bodyEmphasized)
                    .foregroundStyle(AppTheme.primary)
                Text(AppLocalizer.string("配置成功后，图片识别会优先使用你的模型。自定义模型调用失败时，系统会自动回退到内置 Kimi 模型。"))
                    .font(AppTypography.footnote)
                    .foregroundStyle(AppTheme.text)
                    .fixedSize(horizontal: false, vertical: true)
                Text(AppLocalizer.string("推荐配置 Mimo、Kimi 或 Gemini 的视觉模型。其他 Provider 需提供 OpenAI 兼容接口。"))
                    .font(AppTypography.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
        }
    }

    private var providerSection: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(AppLocalizer.string("AI Provider"))
                .font(AppTypography.footnoteEmphasized)
                .foregroundStyle(AppTheme.secondaryText)

            Menu {
                ForEach(AIProvider.allCases) { provider in
                    Button {
                        viewModel.selectProvider(provider)
                    } label: {
                        HStack {
                            Text(AppLocalizer.string(provider.titleKey))
                            if provider == viewModel.provider {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "building.2")
                        .foregroundStyle(AppTheme.primary)
                    Text(AppLocalizer.string(viewModel.provider.titleKey))
                        .font(AppTypography.bodyEmphasized)
                        .foregroundStyle(AppTheme.text)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(AppTypography.captionEmphasized)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .padding(14)
                .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
                }
            }
        }
    }

    private var connectionSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            labeledField("Provider URL") {
                TextField(
                    AppLocalizer.string("Provider URL 示例"),
                    text: $viewModel.baseURL
                )
                .textInputAutocapitalization(.never)
                .keyboardType(.URL)
                .autocorrectionDisabled()
            }

            Divider()

            labeledField("API Key") {
                SecureField(AppLocalizer.string("填写 API Key"), text: $viewModel.apiKey)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
        }
        .padding(.horizontal, 14)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
        }
    }

    private var modelSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(AppLocalizer.string("模型 ID"))
                .font(AppTypography.footnoteEmphasized)
                .foregroundStyle(AppTheme.secondaryText)

            Menu {
                ForEach(viewModel.visionModels) { model in
                    Button {
                        viewModel.selectedModelID = model.id
                    } label: {
                        HStack {
                            Text(model.id)
                            if model.id == viewModel.selectedModelID {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "eye.fill")
                        .foregroundStyle(AppTheme.primary)
                    Text(viewModel.selectedModelID.isEmpty ? AppLocalizer.string("请选择支持视觉的模型") : viewModel.selectedModelID)
                        .font(AppTypography.secondaryEmphasized)
                        .foregroundStyle(viewModel.selectedModelID.isEmpty ? AppTheme.secondaryText : AppTheme.text)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(AppTypography.captionEmphasized)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .padding(14)
                .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
                }
            }

            Text(AppLocalizer.format("检测到视觉模型格式", viewModel.visionModels.count))
                .font(AppTypography.caption)
                .foregroundStyle(AppTheme.secondaryText)
        }
    }

    private var actions: some View {
        VStack(spacing: 10) {
            Button {
                Task { await viewModel.fetchAndDetectModels() }
            } label: {
                Label(AppLocalizer.string("获取并检测模型"), systemImage: "arrow.triangle.2.circlepath")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(FreshwisePrimaryButtonStyle())
            .disabled(!viewModel.canFetch)

            Button {
                Task { await viewModel.testAndSave() }
            } label: {
                Label(AppLocalizer.string("测试并保存"), systemImage: "checkmark.shield.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(FreshwiseSecondaryButtonStyle(color: AppTheme.primary))
            .disabled(!viewModel.canSave)

            if viewModel.isSaved {
                Button(AppLocalizer.string("清除自定义模型"), role: .destructive) {
                    viewModel.clearSavedConfiguration()
                }
                .font(AppTypography.footnoteEmphasized)
            }

            Text(AppLocalizer.string("模型检测会逐个发起轻量视觉请求，可能产生少量费用。"))
                .font(AppTypography.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func labeledField<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(AppLocalizer.string(title))
                .font(AppTypography.secondaryEmphasized)
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 92, alignment: .leading)
            content()
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 14)
    }

    private func statusMessageView(_ message: String, isError: Bool) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundStyle(isError ? AppTheme.red : AppTheme.primary)
            Text(message)
                .font(AppTypography.footnoteEmphasized)
                .foregroundStyle(isError ? AppTheme.red : AppTheme.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((isError ? AppTheme.redSoft : AppTheme.primarySoft).opacity(0.5), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
