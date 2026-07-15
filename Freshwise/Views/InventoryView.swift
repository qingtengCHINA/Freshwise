import SwiftData
import SwiftUI

struct InventoryView: View {
    @Query(sort: \FoodItem.expirationDate) private var foods: [FoodItem]
    @State private var viewModel = InventoryViewModel()

    var body: some View {
        @Bindable var bindings = viewModel
        let filteredFoods = viewModel.filteredFoods(from: foods)
        let filterRevision = "\(viewModel.statusFilter?.rawValue ?? "all")|\(viewModel.storageFilter?.rawValue ?? "all")|\(viewModel.sortOption.rawValue)"

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(AppLocalizer.string("全部库存"))
                    .font(AppTypography.screenTitle)
                    .foregroundStyle(AppTheme.text)
                    .padding(.top, 12)

                searchField(viewModel: viewModel)

                filters(viewModel: viewModel)

                HStack {
                    Text(AppLocalizer.format("食品数量格式", filteredFoods.count))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                    Spacer()
                    Picker(AppLocalizer.string("排序"), selection: $bindings.sortOption.animation(FreshwiseMotion.stateChange)) {
                        ForEach(InventorySortOption.allCases) { option in
                            Text(AppLocalizer.string(option.rawValue)).tag(option)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(AppTheme.primary)
                }

                LazyVStack(spacing: 12) {
                    ForEach(filteredFoods) { food in
                        NavigationLink {
                            FoodDetailView(food: food)
                        } label: {
                            FoodCard(food: food)
                        }
                        .buttonStyle(InteractiveCardStyle())
                    }
                }
                .animation(FreshwiseMotion.layout, value: filterRevision)
                .id(filterRevision)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, AppLayout.tabBarContentPadding)
        }
        .background(AppTheme.background.ignoresSafeArea())
    }

    private func searchField(viewModel: InventoryViewModel) -> some View {
        @Bindable var viewModel = viewModel

        return HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.secondaryText)
            TextField(AppLocalizer.string("搜索名称、分类或位置"), text: $viewModel.searchText)
                .textInputAutocapitalization(.never)
        }
        .padding(.horizontal, 12)
        .frame(height: 46)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
        }
    }

    private func filters(viewModel: InventoryViewModel) -> some View {
        @Bindable var viewModel = viewModel

        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip(title: "全部状态", isSelected: viewModel.statusFilter == nil) {
                        withAnimation(FreshwiseMotion.stateChange) {
                            viewModel.statusFilter = nil
                        }
                    }
                    ForEach([FoodStatus.fresh, .watch, .soon, .today, .expired]) { status in
                        filterChip(title: status.title, isSelected: viewModel.statusFilter == status) {
                            withAnimation(FreshwiseMotion.stateChange) {
                                viewModel.statusFilter = status
                            }
                        }
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip(title: "全部位置", isSelected: viewModel.storageFilter == nil) {
                        withAnimation(FreshwiseMotion.stateChange) {
                            viewModel.storageFilter = nil
                        }
                    }
                    ForEach(StorageLocation.allCases) { storage in
                        filterChip(title: storage.rawValue, isSelected: viewModel.storageFilter == storage) {
                            withAnimation(FreshwiseMotion.stateChange) {
                                viewModel.storageFilter = storage
                            }
                        }
                    }
                }
            }
        }
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(AppLocalizer.string(title))
                .font(AppTypography.footnoteEmphasized)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .foregroundStyle(isSelected ? Color.white : AppTheme.secondaryText)
                .background(isSelected ? AppTheme.primary : AppTheme.card, in: Capsule())
                .overlay {
                    Capsule()
                        .stroke(isSelected ? Color.clear : AppTheme.outline.opacity(0.55), lineWidth: 1)
                }
        }
        .buttonStyle(InteractiveCardStyle())
        .animation(FreshwiseMotion.stateChange, value: isSelected)
    }
}
