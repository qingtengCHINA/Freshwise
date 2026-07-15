import SwiftUI

struct HealthScoreRing: View {
    let score: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var displayedScore = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(AppTheme.surfaceHigh, lineWidth: 18)

            Circle()
                .trim(from: 0, to: CGFloat(displayedScore) / 100)
                .stroke(AppTheme.primary, style: StrokeStyle(lineWidth: 18, lineCap: .round))
                .rotationEffect(.degrees(-90))

            VStack(spacing: 4) {
                Text("\(displayedScore)")
                    .font(.system(size: 46, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(reduceMotion ? .identity : .numericText())
                Text(AppLocalizer.string("厨房健康分"))
                    .font(AppTypography.captionEmphasized)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .frame(width: 184, height: 184)
        .onAppear {
            animate(to: score, fromZero: true)
        }
        .onChange(of: score) { _, newScore in
            animate(to: newScore, fromZero: false)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AppLocalizer.string("厨房健康分"))
        .accessibilityValue("\(score) / 100")
    }

    private func animate(to newScore: Int, fromZero: Bool) {
        let clampedScore = min(max(newScore, 0), 100)
        guard !reduceMotion else {
            displayedScore = clampedScore
            return
        }

        withAnimation(fromZero && displayedScore == 0 ? FreshwiseMotion.chartReveal : FreshwiseMotion.stateChange) {
            displayedScore = clampedScore
        }
    }
}
