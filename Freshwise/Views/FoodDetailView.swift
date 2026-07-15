import SwiftData
import SwiftUI
import UIKit

struct FoodDetailView: View {
    @Bindable var food: FoodItem
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = FoodDetailViewModel()
    @State private var isShowingEditor = false
    @State private var pendingAction: FoodDetailPendingAction?

    private var snapshot: FoodStatusSnapshot {
        FoodStatusCalculator.snapshot(for: food)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                hero

                statusPanel

                editableDetails

                if let adviceText = adviceText {
                    AdviceCard(title: "行动建议", bodyText: adviceText, systemImage: "lightbulb.fill")
                }

                if !food.nutritionText.isEmpty {
                    infoCard(title: "营养成分表", text: food.nutritionText, icon: "list.clipboard.fill")
                }

                if !food.extractedText.isEmpty {
                    infoCard(title: "包装文字", text: food.extractedText, icon: "text.viewfinder")
                }

                if !food.notes.isEmpty {
                    infoCard(title: "备注", text: food.notes, icon: "note.text")
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 92)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle(food.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(AppLocalizer.string("编辑")) {
                    isShowingEditor = true
                }
                .fontWeight(.semibold)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    pendingAction = .delete
                } label: {
                    Image(systemName: "trash")
                }
                .accessibilityLabel(AppLocalizer.string("删除"))
                .accessibilityHint(AppLocalizer.string("删除后无法恢复，也会取消相关提醒。"))
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomActions
        }
        .sheet(isPresented: $isShowingEditor) {
            EditFoodView(food: food)
        }
        .alert(item: $pendingAction) { action in
            switch action {
            case .delete:
                Alert(
                    title: Text(AppLocalizer.string("删除这件食品？")),
                    message: Text(AppLocalizer.string("删除后无法恢复，也会取消相关提醒。")),
                    primaryButton: .destructive(Text(AppLocalizer.string("删除"))) {
                        viewModel.delete(food, modelContext: modelContext)
                        dismiss()
                    },
                    secondaryButton: .cancel(Text(AppLocalizer.string("取消")))
                )
            case .discard:
                Alert(
                    title: Text(AppLocalizer.string("标记为已丢弃？")),
                    primaryButton: .destructive(Text(AppLocalizer.string("丢弃"))) {
                        viewModel.markDiscarded(food, modelContext: modelContext)
                        dismiss()
                    },
                    secondaryButton: .cancel(Text(AppLocalizer.string("取消")))
                )
            case .consume:
                Alert(
                    title: Text(AppLocalizer.string("标记为已食用？")),
                    primaryButton: .default(Text(AppLocalizer.string("已食用"))) {
                        viewModel.markConsumed(food, modelContext: modelContext)
                        dismiss()
                    },
                    secondaryButton: .cancel(Text(AppLocalizer.string("取消")))
                )
            }
        }
        .onChange(of: food.expirationDate) { _, _ in
            Task { await viewModel.updateDates(food, modelContext: modelContext) }
        }
        .onChange(of: food.reminderEnabled) { _, _ in
            Task { await viewModel.updateDates(food, modelContext: modelContext) }
        }
    }

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            if let data = food.imageData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    AppTheme.surfaceHigh
                    Image(systemName: food.category.iconName)
                        .font(.system(size: 84, weight: .semibold))
                        .foregroundStyle(AppTheme.primary)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(food.name)
                    .font(AppTypography.title2Emphasized)
                    .foregroundStyle(Color.white)
                    .shadow(radius: 8)
                StatusBadge(status: snapshot.status, text: snapshot.remainingText)
            }
            .padding(16)
        }
        .frame(height: 240)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.5), lineWidth: 1)
        }
    }

    private var statusPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(snapshot.remainingText)
                        .font(AppTypography.title2Emphasized)
                    Text("\(AppLocalizer.string(food.category.rawValue)) · \(AppLocalizer.string(food.storageLocation.rawValue)) · \(food.quantityDescription)")
                        .font(AppTypography.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Spacer()
                StatusBadge(status: snapshot.status)
            }

            FreshnessProgressBar(snapshot: snapshot)
        }
        .padding(14)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
        }
    }

    private var editableDetails: some View {
        VStack(spacing: 0) {
            detailRow("分类", value: AppLocalizer.string(food.category.rawValue))
            Divider()
            detailRow("数量", value: food.quantityDescription)
            Divider()
            detailRow("购买日期", value: food.purchaseDate.formatted(date: .abbreviated, time: .omitted))
            Divider()

            DatePicker(AppLocalizer.string("保质期"), selection: $food.expirationDate, displayedComponents: .date)
                .padding(.vertical, 13)

            Divider()
            Toggle(AppLocalizer.string("已开封"), isOn: $food.isOpened)
                .padding(.vertical, 13)
                .onChange(of: food.isOpened) { _, newValue in
                    if newValue, food.openedDate == nil {
                        food.openedDate = .now
                    }
                }

            if food.isOpened {
                Divider()
                DatePicker(
                    AppLocalizer.string("开封日期"),
                    selection: Binding(
                        get: { food.openedDate ?? .now },
                        set: { food.openedDate = $0 }
                    ),
                    displayedComponents: .date
                )
                .padding(.vertical, 13)
            }

            Divider()
            Toggle(AppLocalizer.string("到期提醒"), isOn: $food.reminderEnabled)
                .padding(.vertical, 13)
        }
        .font(AppTypography.body)
        .padding(.horizontal, 12)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
        }
    }

    private var adviceText: String? {
        if !food.aiSummary.isEmpty {
            return food.aiSummary
        }

        if let local = ShelfLifeAdvisor.localAdvice(name: food.name, category: food.category, storage: food.storageLocation, isOpened: food.isOpened) {
            return local.reason
        }

        switch snapshot.status {
        case .expired:
            return "已超过建议期限，食用前务必检查外观、气味和包装说明。"
        case .today:
            return "今天到期，建议优先安排烹饪、分享或冷冻处理。"
        case .soon:
            return "进入临期阶段，建议放到首页优先处理区。"
        case .watch:
            return "需要关注保质期变化，可提前规划菜谱。"
        default:
            return nil
        }
    }

    private func detailRow(_ title: String, value: String) -> some View {
        HStack {
            Text(AppLocalizer.string(title))
                .foregroundStyle(AppTheme.secondaryText)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
        .padding(.vertical, 13)
    }

    private func infoCard(title: String, text: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(AppLocalizer.string(title), systemImage: icon)
            .font(AppTypography.captionEmphasized)
                .foregroundStyle(AppTheme.secondaryText)
            Text(text)
                .font(AppTypography.body)
                .foregroundStyle(AppTheme.text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
        }
    }

    private var bottomActions: some View {
        HStack(spacing: 12) {
            Button(role: .destructive) {
                pendingAction = .discard
            } label: {
                Label(AppLocalizer.string("丢弃"), systemImage: "trash.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryActionStyle(color: AppTheme.red))

            Button {
                pendingAction = .consume
            } label: {
                Label(AppLocalizer.string("已食用"), systemImage: "checkmark.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryActionStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }
}

private enum FoodDetailPendingAction: String, Identifiable {
    case delete
    case discard
    case consume

    var id: String { rawValue }
}

private struct PrimaryActionStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTypography.button)
            .padding(.vertical, 14)
            .foregroundStyle(Color.white)
            .background(AppTheme.primary.opacity(configuration.isPressed ? 0.82 : 1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(FreshwiseMotion.press, value: configuration.isPressed)
    }
}

private struct SecondaryActionStyle: ButtonStyle {
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTypography.button)
            .padding(.vertical, 14)
            .foregroundStyle(color)
            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(color.opacity(configuration.isPressed ? 0.5 : 1), lineWidth: 1.5)
            }
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(FreshwiseMotion.press, value: configuration.isPressed)
    }
}
