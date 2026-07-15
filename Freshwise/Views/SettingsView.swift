import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FoodItem.createdAt, order: .reverse) private var foods: [FoodItem]

    @State private var viewModel = SettingsViewModel()
    @State private var showsDeleteAllConfirmation = false
    @State private var showsCustomModel = false
    @State private var dataMessage: String?

    @AppStorage("appAppearance") private var appAppearance = AppAppearance.system.rawValue
    @AppStorage("appLanguage") private var appLanguage = AppLanguage.simplifiedChinese.rawValue

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                accountSection
                appSection
                dataSection
                aboutSection
                appFooter
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, AppLayout.tabBarContentPadding)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationDestination(isPresented: $showsCustomModel) {
            CustomModelView()
        }
        .task {
            await viewModel.loadNotificationStatus()
        }
        .confirmationDialog(AppLocalizer.string("彻底删除全部记录？"), isPresented: $showsDeleteAllConfirmation, titleVisibility: .visible) {
            Button(AppLocalizer.string("彻底删除全部记录"), role: .destructive) {
                deleteAllFoods()
            }
            Button(AppLocalizer.string("取消"), role: .cancel) {}
        } message: {
            Text(AppLocalizer.string("此操作会删除本机所有食品记录并取消相关提醒，无法撤销。"))
        }
    }

    private var header: some View {
        Text(AppLocalizer.string("设置"))
            .font(AppTypography.screenTitle)
            .foregroundStyle(AppTheme.text)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var accountSection: some View {
        settingsSection("账户") {
            settingsRow(icon: "person.crop.circle", title: "账户设置", value: "本地账户")
            Divider()
            settingsRow(icon: "creditcard", title: "订阅", value: "未来采用", highlightValue: true)
        }
    }

    private var appSection: some View {
        settingsSection("应用") {
            pickerRow(
                icon: "moon.stars",
                title: "外观",
                selection: $appAppearance,
                values: AppAppearance.allCases.map(\.rawValue),
                valueTitle: { AppAppearance(rawValue: $0)?.title ?? AppAppearance.system.title }
            )

            Divider()

            pickerRow(
                icon: "character.book.closed",
                title: "语言",
                selection: $appLanguage,
                values: AppLanguage.allCases.map(\.rawValue),
                valueTitle: { AppLanguage(rawValue: $0)?.title ?? AppLanguage.simplifiedChinese.title }
            )

            Divider()

            Button {
                Task { await viewModel.requestNotificationAuthorization() }
            } label: {
                settingsRow(icon: "bell", title: "通知", value: viewModel.notificationStatusText, showsChevron: true)
            }
            .buttonStyle(InteractiveCardStyle())

            Divider()

            Button {
                showsCustomModel = true
            } label: {
                settingsRow(icon: "cpu", title: "自定义模型", value: CustomAIModelStore.summary, showsChevron: true)
            }
            .buttonStyle(InteractiveCardStyle())
        }
    }

    private var dataSection: some View {
        settingsSection("本地数据") {
            settingsRow(icon: "tray.full", title: "食品记录", value: "\(foods.count)")

            Divider()

            Button(role: .destructive) {
                showsDeleteAllConfirmation = true
            } label: {
                settingsRow(icon: "trash", title: "彻底删除全部记录", value: nil, showsChevron: true, destructive: true)
            }
            .buttonStyle(InteractiveCardStyle())

            if let dataMessage {
                Divider()
                Text(dataMessage)
                    .font(AppTypography.footnoteEmphasized)
                    .foregroundStyle(AppTheme.primary)
                    .padding(.vertical, 12)
            }
        }
    }

    private var aboutSection: some View {
        settingsSection("关于") {
            Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!) {
                settingsRow(icon: "doc.text", title: "服务条款", value: nil, showsChevron: true)
            }
            .buttonStyle(InteractiveCardStyle())

            Divider()

            Link(destination: URL(string: "https://www.freeprivacypolicy.com/live/2d6b2ea4-a712-4e96-a461-6339e1e8effc")!) {
                settingsRow(icon: "lock", title: "隐私声明", value: nil, showsChevron: true)
            }
            .buttonStyle(InteractiveCardStyle())

            Divider()

            Link(destination: URL(string: "https://qingtengstudio.com/")!) {
                settingsRow(icon: "bubble.left.and.bubble.right", title: "反馈", value: nil, showsChevron: true)
            }
            .buttonStyle(InteractiveCardStyle())
        }
    }

    private var appFooter: some View {
        VStack(spacing: 5) {
            Text("v\(appVersion)")
            Text("Made By QingTengStudio")
        }
        .font(AppTypography.caption)
        .foregroundStyle(AppTheme.secondaryText.opacity(0.72))
        .frame(maxWidth: .infinity)
        .padding(.top, 18)
        .padding(.bottom, 8)
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    }

    private func settingsSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(AppLocalizer.string(title))
                .font(AppTypography.sectionTitle)
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.horizontal, 2)

            VStack(spacing: 0) {
                content()
            }
            .padding(.horizontal, 14)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private func pickerRow(
        icon: String,
        title: String,
        selection: Binding<String>,
        values: [String],
        valueTitle: @escaping (String) -> String
    ) -> some View {
        HStack(spacing: 14) {
            rowIcon(icon, destructive: false)

            Text(AppLocalizer.string(title))
                .font(AppTypography.bodyEmphasized)
                .foregroundStyle(AppTheme.text)

            Spacer()

            Menu {
                ForEach(values, id: \.self) { value in
                    Button {
                        selection.wrappedValue = value
                    } label: {
                        HStack {
                            Text(AppLocalizer.string(valueTitle(value)))
                            if selection.wrappedValue == value {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(AppLocalizer.string(valueTitle(selection.wrappedValue)))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundStyle(AppTheme.secondaryText)
            }
            .accessibilityLabel(AppLocalizer.string(title))
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func settingsRow(
        icon: String,
        title: String,
        value: String?,
        showsChevron: Bool = false,
        highlightValue: Bool = false,
        destructive: Bool = false
    ) -> some View {
        HStack(spacing: 14) {
            rowIcon(icon, destructive: destructive)

            Text(AppLocalizer.string(title))
                .font(AppTypography.bodyEmphasized)
                .foregroundStyle(destructive ? AppTheme.red : AppTheme.text)

            Spacer()

            if let value {
                Text(AppLocalizer.string(value))
                    .font(highlightValue ? AppTypography.secondaryEmphasized : AppTypography.secondary)
                    .foregroundStyle(highlightValue ? AppTheme.red : AppTheme.secondaryText)
                    .lineLimit(1)
            }

            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func rowIcon(_ name: String, destructive: Bool) -> some View {
        Image(systemName: name)
            .font(.system(size: 22, weight: .medium))
            .foregroundStyle(destructive ? AppTheme.red : AppTheme.text)
            .frame(width: 30, height: 30)
    }

    private func deleteAllFoods() {
        let foodIDs = foods.map(\.id)

        for food in foods {
            modelContext.delete(food)
        }

        do {
            try modelContext.save()
            dataMessage = AppLocalizer.string("已删除全部食品记录。")
            Task { await NotificationScheduler.shared.cancelNotifications(foodIDs: foodIDs) }
        } catch {
            dataMessage = "\(AppLocalizer.string("删除失败"))：\(error.localizedDescription)"
        }
    }
}
