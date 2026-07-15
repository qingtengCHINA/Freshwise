import XCTest
@testable import Freshwise

final class ShelfLifeAdvisorTests: XCTestCase {
    func testWatermelonFridgeAdvice() {
        let advice = ShelfLifeAdvisor.localAdvice(name: "切开西瓜", category: .fruit, storage: .fridge, isOpened: true)

        XCTAssertEqual(advice?.minDays, 3)
        XCTAssertEqual(advice?.maxDays, 3)
    }

    func testLeftoversFridgeAdvice() {
        let advice = ShelfLifeAdvisor.localAdvice(name: "昨晚剩菜", category: .leftovers, storage: .fridge, isOpened: true)

        XCTAssertEqual(advice?.minDays, 2)
        XCTAssertEqual(advice?.maxDays, 2)
    }

    func testOpenedMilkAdvice() {
        let advice = ShelfLifeAdvisor.localAdvice(name: "牛奶", category: .drink, storage: .fridge, isOpened: true)

        XCTAssertEqual(advice?.minDays, 3)
        XCTAssertEqual(advice?.maxDays, 5)
    }

    func testFrozenFoodAdvice() {
        let advice = ShelfLifeAdvisor.localAdvice(name: "冷冻水饺", category: .frozen, storage: .freezer, isOpened: false)

        XCTAssertEqual(advice?.minDays, 30)
        XCTAssertEqual(advice?.maxDays, 90)
    }
}
