import XCTest
@testable import Freshwise

final class CustomAIModelTests: XCTestCase {
    func testProviderDefaultsAndDisplayTitles() {
        XCTAssertEqual(AIProvider.mimo.titleKey, "Mimo")
        XCTAssertEqual(AIProvider.kimi.titleKey, "Kimi")
        XCTAssertEqual(AIProvider.gemini.titleKey, "Gemini")
        XCTAssertEqual(AIProvider.other.titleKey, "其他")
        XCTAssertEqual(AIProvider.mimo.defaultBaseURL, "https://api.xiaomimimo.com/v1")
        XCTAssertEqual(AIProvider.kimi.defaultBaseURL, "https://api.moonshot.cn/v1")
        XCTAssertEqual(AIProvider.gemini.defaultBaseURL, "https://generativelanguage.googleapis.com/v1beta")
    }

    func testVisionModelCandidateOnlyReportsSupportedAfterProbe() {
        let unknown = AIModelCandidate(id: "custom-model", displayName: "custom-model")
        let supported = AIModelCandidate(
            id: "mimo-v2.5",
            displayName: "mimo-v2.5",
            visionSupport: .supported
        )

        XCTAssertFalse(unknown.isVisionSupported)
        XCTAssertTrue(supported.isVisionSupported)
    }

    func testRecognitionPromptRequiresSystemControlledFields() {
        let prompt = FoodRecognitionPrompt.make()

        XCTAssertTrue(prompt.contains("名称"))
        XCTAssertTrue(prompt.contains("分类"))
        XCTAssertTrue(prompt.contains("数量"))
        XCTAssertTrue(prompt.contains("存放位置"))
        XCTAssertTrue(prompt.contains("营养成分表"))
        XCTAssertTrue(prompt.contains("保质期"))
        XCTAssertTrue(prompt.contains("JSON 对象"))
    }
}
