import SwiftUI

enum FreshwiseMotion {
    static let press = Animation.easeOut(duration: 0.14)
    static let stateChange = Animation.easeOut(duration: 0.18)
    static let layout = Animation.easeInOut(duration: 0.22)
    static let panel = Animation.spring(response: 0.28, dampingFraction: 0.86)
    static let chartReveal = Animation.easeOut(duration: 0.30)
    static let launchReveal = Animation.easeOut(duration: 0.48)
    static let launchSheen = Animation.easeInOut(duration: 0.76)
    static let launchExit = Animation.easeIn(duration: 0.34)
    static let reducedStateChange = Animation.easeOut(duration: 0.12)
}

enum FreshwiseMotionPolicy {
    static func transition(_ animated: AnyTransition, reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : animated
    }
}
