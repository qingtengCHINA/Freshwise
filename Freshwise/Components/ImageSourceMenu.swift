import SwiftUI

struct ImageSourceMenu: View {
    let onSelect: (ImagePickerSource) -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "photo.badge.plus")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(AppTheme.primary)
                    .frame(width: 30)

                VStack(alignment: .leading, spacing: 4) {
                    Text(AppLocalizer.string("添加食品照片"))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(AppTheme.text)
                    Text(AppLocalizer.string("拍摄或选择食品、包装、日期和营养成分表照片。"))
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(AppTheme.secondaryText)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(InteractiveCardStyle())
                .accessibilityLabel(AppLocalizer.string("取消"))
            }

            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                sourceButton(title: "拍摄照片", systemImage: "camera.fill", source: .camera)
            }
            sourceButton(title: "从相册选择", systemImage: "photo.on.rectangle.angled", source: .photoLibrary)
        }
        .padding(14)
        .frame(maxWidth: 286)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.14), radius: 18, x: 0, y: 8)
    }

    private func sourceButton(title: String, systemImage: String, source: ImagePickerSource) -> some View {
        Button {
            onSelect(source)
        } label: {
            Label(AppLocalizer.string(title), systemImage: systemImage)
                .font(.system(size: 15, weight: .bold))
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .foregroundStyle(AppTheme.primary)
                .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(InteractiveCardStyle())
    }
}

struct RecognitionReviewBanner: View {
    let fieldCount: Int
    let needsManualReview: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: needsManualReview ? "checkmark.circle" : "checkmark.seal.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(AppTheme.primary)

            VStack(alignment: .leading, spacing: 3) {
                Text(AppLocalizer.string("AI识别已完成"))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(AppTheme.text)
                Text(AppLocalizer.format("AI识别字段格式", fieldCount))
                    .font(.system(size: 12))
                    .foregroundStyle(AppTheme.secondaryText)
                if needsManualReview {
                    Text(AppLocalizer.string("请核对保质期、外观、气味和包装说明。"))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppTheme.orange)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(AppTheme.primarySoft.opacity(0.42), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(AppTheme.primary.opacity(0.25), lineWidth: 1)
        }
    }
}
