import SwiftUI

struct FreshnessProgressBar: View {
    let snapshot: FoodStatusSnapshot
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var displayProgress: CGFloat {
        max(0.08, 1 - snapshot.progress)
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(AppTheme.surfaceHigh)

                Capsule()
                    .fill(snapshot.status.foregroundColor)
                    .frame(width: proxy.size.width * displayProgress)
            }
        }
        .frame(height: 7)
        .animation(reduceMotion ? FreshwiseMotion.reducedStateChange : FreshwiseMotion.layout, value: displayProgress)
        .accessibilityLabel(AppLocalizer.string("剩余保鲜进度"))
        .accessibilityValue(snapshot.remainingText)
    }
}
