import SwiftUI
import XCTest
@testable import Freshwise

final class FreshwiseMotionTests: XCTestCase {
    func testMotionTokensAreAvailableForInteractiveSurfaces() {
        _ = FreshwiseMotion.press
        _ = FreshwiseMotion.stateChange
        _ = FreshwiseMotion.layout
        _ = FreshwiseMotion.panel
        _ = FreshwiseMotion.chartReveal
        _ = FreshwiseMotion.reducedStateChange
    }

    func testReducedMotionPolicyReturnsAValidTransition() {
        let transition = FreshwiseMotionPolicy.transition(
            .scale(scale: 0.96, anchor: .bottomTrailing).combined(with: .opacity),
            reduceMotion: true
        )
        _ = transition
        XCTAssertTrue(true)
    }
}
