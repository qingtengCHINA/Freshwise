import XCTest
@testable import Freshwise

final class KimiVisionServiceTests: XCTestCase {
    func testDecodesChineseJsonContractAndShelfLifeDays() throws {
        let service = KimiVisionService(
            configuration: KimiConfiguration(
                apiKey: "",
                endpoint: URL(string: "https://api.kimi.com/coding/v1/chat/completions")!,
                model: "kimi-for-coding"
            )
        )

        let result = try service.decodeRecognition(
            from: """
            {
              "名称": "燕麦奶",
              "分类": "饮品",
              "数量": "2瓶",
              "单位": "瓶",
              "存放位置": "冷藏室",
              "营养成分表": {
                "能量": "240kJ",
                "蛋白质": "1.2g"
              },
              "保质期": "100天",
              "包装文字": "保质期 100 天",
              "备注": "未见开封痕迹",
              "AI建议": "按包装说明冷藏保存。"
            }
            """
        )

        XCTAssertEqual(result.name, "燕麦奶")
        XCTAssertEqual(result.category, .drink)
        XCTAssertEqual(result.quantity, 2)
        XCTAssertEqual(result.unit, .bottle)
        XCTAssertEqual(result.storageLocation, .fridge)
        XCTAssertEqual(result.shelfLifeMinDays, 100)
        XCTAssertEqual(result.shelfLifeMaxDays, 100)
        XCTAssertTrue(result.nutritionText.contains("能量: 240kJ"))
        XCTAssertTrue(result.nutritionText.contains("蛋白质: 1.2g"))
        XCTAssertEqual(result.extractedText, "保质期 100 天")
        XCTAssertEqual(result.aiSummary, "按包装说明冷藏保存。")
    }

    func testDecodesKimi25PackagedSnackResponseWithNetWeight() throws {
        let service = KimiVisionService(
            configuration: KimiConfiguration(
                apiKey: "",
                endpoint: URL(string: "https://api.kimi.com/coding/v1/chat/completions")!,
                model: "kimi-2.5"
            )
        )

        let result = try service.decodeRecognition(
            from: """
            {"名称":"福帝奥开心果","分类":"坚果炒货","数量":"1罐（净含量388g）","存放位置":"阴凉干燥处","营养成分表":"未识别（图片信息不足）","保质期":"210天"}
            """
        )

        XCTAssertEqual(result.name, "福帝奥开心果")
        XCTAssertEqual(result.category, .snack)
        XCTAssertEqual(result.quantity, 388)
        XCTAssertEqual(result.unit, .gram)
        XCTAssertEqual(result.storageLocation, .pantry)
        XCTAssertEqual(result.shelfLifeMinDays, 210)
        XCTAssertEqual(result.shelfLifeMaxDays, 210)
    }
}
