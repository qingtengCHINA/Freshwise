import SwiftData
import SwiftUI

struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext
    @SceneStorage("selectedRootTab") private var selectedTab = RootTab.home.rawValue

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView(onAddFood: { selectedTab = RootTab.add.rawValue })
            }
            .tabItem {
                Label(AppLocalizer.string("首页"), systemImage: "house.fill")
            }
            .tag(RootTab.home.rawValue)

            NavigationStack {
                InventoryView()
            }
            .tabItem {
                Label(AppLocalizer.string("库存"), systemImage: "list.bullet.rectangle.fill")
            }
            .tag(RootTab.inventory.rawValue)

            NavigationStack {
                AddFoodView()
            }
            .tabItem {
                Label(AppLocalizer.string("添加"), systemImage: "camera.viewfinder")
            }
            .tag(RootTab.add.rawValue)

            NavigationStack {
                StatisticsView()
            }
            .tabItem {
                Label(AppLocalizer.string("统计"), systemImage: "chart.pie.fill")
            }
            .tag(RootTab.statistics.rawValue)

            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label(AppLocalizer.string("我的"), systemImage: "person.crop.circle.fill")
            }
            .tag(RootTab.settings.rawValue)
        }
        .tint(AppTheme.primary)
        .task {
            LegacySampleDataCleaner.removeSeededFoodsIfPresent(modelContext: modelContext)
        }
    }
}

private enum RootTab: String {
    case home
    case inventory
    case add
    case statistics
    case settings
}
