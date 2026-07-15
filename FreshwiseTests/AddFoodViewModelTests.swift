import XCTest
@testable import Freshwise

@MainActor
final class AddFoodViewModelTests: XCTestCase {
    func testTemplateValuesSurviveLowConfidenceRecognition() {
        let viewModel = AddFoodViewModel()
        let template = QuickFoodTemplate.defaults.first { $0.title == "切开西瓜" }!

        viewModel.applyTemplate(template)
        let templateExpiry = viewModel.expirationDate

        viewModel.applyRecognition(
            KimiFoodRecognitionResult(
                name: "瀑布风景",
                category: .other,
                quantity: 0,
                unit: .piece,
                storageLocation: .other,
                isOpened: false,
                shelfLifeMinDays: 0,
                shelfLifeMaxDays: 0,
                nutritionText: "",
                extractedText: "",
                notes: "图片内容不是食品。",
                aiSummary: "无法识别食品保鲜信息。"
            )
        )

        XCTAssertEqual(viewModel.name, "切开西瓜")
        XCTAssertEqual(viewModel.category, .fruit)
        XCTAssertEqual(viewModel.quantityText, "1")
        XCTAssertEqual(viewModel.unit, .box)
        XCTAssertEqual(viewModel.storageLocation, .fridge)
        XCTAssertEqual(viewModel.isOpened, true)
        XCTAssertEqual(viewModel.expirationDate, templateExpiry)
        XCTAssertEqual(viewModel.aiSummary, "无法识别食品保鲜信息。")
    }

    func testRecognitionAutofillsWhenTemplateWasNotApplied() {
        let viewModel = AddFoodViewModel()
        let purchaseDate = viewModel.purchaseDate

        viewModel.applyRecognition(
            KimiFoodRecognitionResult(
                name: "鲜牛奶",
                category: .drink,
                quantity: 2,
                unit: .bottle,
                storageLocation: .fridge,
                isOpened: true,
                shelfLifeMinDays: 3,
                shelfLifeMaxDays: 5,
                nutritionText: "蛋白质 3.2g",
                extractedText: "鲜牛奶 950ml",
                notes: "冷藏保存。",
                aiSummary: "已识别为冷藏牛奶。"
            )
        )

        XCTAssertEqual(viewModel.name, "鲜牛奶")
        XCTAssertEqual(viewModel.category, .drink)
        XCTAssertEqual(viewModel.quantityText, "2")
        XCTAssertEqual(viewModel.unit, .bottle)
        XCTAssertEqual(viewModel.storageLocation, .fridge)
        XCTAssertEqual(viewModel.isOpened, true)
        XCTAssertEqual(viewModel.nutritionText, "蛋白质 3.2g")
        XCTAssertEqual(viewModel.extractedText, "鲜牛奶 950ml")
        XCTAssertEqual(viewModel.aiSummary, "已识别为冷藏牛奶。")
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: purchaseDate, to: viewModel.expirationDate).day, 5)
    }

    func testShelfLifeFromRecognitionUsesPurchaseDateAsBaseDate() {
        let viewModel = AddFoodViewModel()
        let calendar = Calendar.current
        viewModel.purchaseDate = calendar.date(from: DateComponents(year: 2026, month: 7, day: 1))!
        viewModel.openedDate = calendar.date(from: DateComponents(year: 2026, month: 7, day: 10))!
        viewModel.isOpened = true

        viewModel.applyRecognition(
            KimiFoodRecognitionResult(
                name: "包装食品",
                category: .packaged,
                quantity: 1,
                unit: .bag,
                storageLocation: .pantry,
                isOpened: nil,
                shelfLifeMinDays: 100,
                shelfLifeMaxDays: 100,
                nutritionText: "",
                extractedText: "保质期100天",
                notes: "",
                aiSummary: ""
            )
        )

        XCTAssertEqual(viewModel.expirationDate, calendar.date(from: DateComponents(year: 2026, month: 10, day: 9)))
    }
}
