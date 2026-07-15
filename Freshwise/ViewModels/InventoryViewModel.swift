import Foundation
import Observation

enum InventorySortOption: String, CaseIterable, Identifiable {
    case expiryAscending = "到期优先"
    case newest = "最近添加"
    case name = "名称"
    case quantity = "数量"

    var id: String { rawValue }
}

@Observable
final class InventoryViewModel {
    var searchText = ""
    var statusFilter: FoodStatus?
    var storageFilter: StorageLocation?
    var sortOption: InventorySortOption = .expiryAscending

    func filteredFoods(from foods: [FoodItem]) -> [FoodItem] {
        var result = foods

        if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let needle = searchText.lowercased()
            result = result.filter {
                $0.name.lowercased().contains(needle)
                    || $0.category.rawValue.lowercased().contains(needle)
                    || $0.storageLocation.rawValue.lowercased().contains(needle)
            }
        }

        if let statusFilter {
            result = result.filter { FoodStatusCalculator.status(for: $0) == statusFilter }
        }

        if let storageFilter {
            result = result.filter { $0.storageLocation == storageFilter }
        }

        switch sortOption {
        case .expiryAscending:
            return result.sorted { $0.expirationDate < $1.expirationDate }
        case .newest:
            return result.sorted { $0.createdAt > $1.createdAt }
        case .name:
            return result.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .quantity:
            return result.sorted { $0.quantity > $1.quantity }
        }
    }
}
