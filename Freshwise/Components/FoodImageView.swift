import SwiftUI
import UIKit

struct FoodImageView: View {
    let food: FoodItem
    var size: CGFloat = 52
    @State private var decodedImage: UIImage?

    var body: some View {
        Group {
            if let image = decodedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                        .fill(AppTheme.surface)
                    Image(systemName: food.category.iconName)
                        .font(.system(size: size * 0.42, weight: .semibold))
                        .foregroundStyle(AppTheme.primary)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
        }
        .accessibilityHidden(true)
        .task(id: imageRevision) {
            decodedImage = await ImageDataProcessor.decodedImage(from: food.imageData)
        }
    }

    private var imageRevision: String {
        "\(food.id.uuidString)-\(food.updatedAt.timeIntervalSince1970)-\(food.imageData?.count ?? 0)"
    }
}
