import SwiftUI
import UIKit
import ImageIO

struct LaunchAnimationView: View {
    private static let logoAssetName = "freshwise-logo-2048"

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    let onFinished: () -> Void

    @State private var hasStarted = false
    @State private var logoOpacity = 0.0
    @State private var logoScale = 0.94
    @State private var shineOffset: CGFloat = -220
    @State private var shineOpacity = 0.0
    @State private var cachedLogoImage: UIImage?

    var body: some View {
        GeometryReader { geometry in
            let logoSize = min(220, geometry.size.width * 0.54)

            ZStack {
                backgroundColor
                    .ignoresSafeArea()

                ZStack {
                    logoImage(size: logoSize)

                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    .clear,
                                    Color.white.opacity(colorScheme == .dark ? 0.56 : 0.46),
                                    .clear
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: logoSize * 0.28, height: logoSize * 1.5)
                        .rotationEffect(.degrees(18))
                        .offset(x: shineOffset)
                        .frame(width: logoSize, height: logoSize)
                        .mask {
                            logoImage(size: logoSize)
                        }
                        .opacity(shineOpacity)
                        .blendMode(.screen)
                }
                .frame(width: logoSize, height: logoSize)
                .scaleEffect(logoScale)
                .opacity(logoOpacity)
                .accessibilityHidden(true)
            }
            .animation(FreshwiseMotion.layout, value: colorScheme)
            .onChange(of: scenePhase, initial: true) { _, phase in
                guard phase == .active, !hasStarted else { return }
                Task { @MainActor in
                    await playAnimation()
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("鲜知")
    }

    private var backgroundColor: Color {
        AppTheme.background
    }

    private static func loadLogoImage() -> UIImage? {
        guard let path = Bundle.main.path(forResource: Self.logoAssetName, ofType: "png") else {
            return nil
        }

        guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil) else {
            return nil
        }

        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 512
        ]

        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return UIImage(cgImage: image)
    }

    @ViewBuilder
    private func logoImage(size: CGFloat) -> some View {
        if let cachedLogoImage {
            Image(uiImage: cachedLogoImage)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .brightness(colorScheme == .dark ? 0.42 : 0)
        } else {
            Color.clear
                .frame(width: size, height: size)
        }
    }

    @MainActor
    private func playAnimation() async {
        guard !hasStarted else { return }
        hasStarted = true
        cachedLogoImage = Self.loadLogoImage()

        // Let the static system launch screen hand off before animating the in-app layer.
        try? await Task.sleep(for: .milliseconds(450))

        if reduceMotion {
            logoOpacity = 1
            logoScale = 1
            try? await Task.sleep(for: .milliseconds(180))
            onFinished()
            return
        }

        withAnimation(FreshwiseMotion.launchReveal) {
            logoOpacity = 1
            logoScale = 1
        }

        try? await Task.sleep(for: .milliseconds(300))

        withAnimation(FreshwiseMotion.launchSheen) {
            shineOffset = 220
            shineOpacity = 1
        }

        try? await Task.sleep(for: .milliseconds(430))

        withAnimation(FreshwiseMotion.launchExit) {
            logoOpacity = 0
        }

        try? await Task.sleep(for: .milliseconds(300))
        onFinished()
    }
}
