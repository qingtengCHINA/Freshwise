import SwiftUI

struct AppShellView: View {
    let languageKey: String

    @State private var showsLaunchAnimation = true

    var body: some View {
        ZStack {
            RootTabView()
                .id(languageKey)

            if showsLaunchAnimation {
                LaunchAnimationView {
                    withAnimation(FreshwiseMotion.layout) {
                        showsLaunchAnimation = false
                    }
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .animation(FreshwiseMotion.layout, value: showsLaunchAnimation)
    }
}
