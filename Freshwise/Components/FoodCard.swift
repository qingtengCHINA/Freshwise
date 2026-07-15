import SwiftUI

struct FoodCard: View {
    let food: FoodItem
    var showsProgress = true

    private var snapshot: FoodStatusSnapshot {
        FoodStatusCalculator.snapshot(for: food)
    }

    var body: some View {
        AppCard {
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    FoodImageView(food: food)

                    VStack(alignment: .leading, spacing: 5) {
                        Text(food.name)
                            .font(AppTypography.cardTitle)
                            .foregroundStyle(AppTheme.text)
                            .lineLimit(1)

                        Text("\(AppLocalizer.string(food.category.rawValue)) · \(AppLocalizer.string(food.storageLocation.rawValue)) · \(food.quantityDescription)")
                            .font(AppTypography.footnote)
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 8)

                    StatusBadge(status: snapshot.status, text: snapshot.remainingText)
                }

                if showsProgress {
                    FreshnessProgressBar(snapshot: snapshot)
                }
            }
            .padding(12)
        }
    }
}
