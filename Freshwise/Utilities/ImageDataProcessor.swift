import UIKit

enum ImageDataProcessor {
    static func decodedImage(from data: Data?) async -> UIImage? {
        guard let data else { return nil }
        return await Task.detached(priority: .utility) {
            UIImage(data: data)
        }.value
    }

    static func normalizedJPEGData(from image: UIImage, maxDimension: CGFloat = 1600, compressionQuality: CGFloat = 0.82) -> Data {
        let size = image.size
        let longestSide = max(size.width, size.height)
        let scale = longestSide > maxDimension ? maxDimension / longestSide : 1
        let targetSize = CGSize(width: size.width * scale, height: size.height * scale)

        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }

        return resized.jpegData(compressionQuality: compressionQuality) ?? image.jpegData(compressionQuality: compressionQuality) ?? Data()
    }

    static func normalizedJPEGData(from data: Data, maxDimension: CGFloat = 1600, compressionQuality: CGFloat = 0.82) -> Data {
        guard let image = UIImage(data: data) else { return data }
        let normalized = normalizedJPEGData(from: image, maxDimension: maxDimension, compressionQuality: compressionQuality)
        return normalized.isEmpty ? data : normalized
    }
}
