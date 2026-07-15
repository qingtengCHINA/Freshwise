import XCTest
@testable import Freshwise

final class FoodStatusCalculatorTests: XCTestCase {
    private var calendar: Calendar!

    override func setUp() {
        super.setUp()
        calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    }

    func testFreshAtSixtyPercentRemaining() {
        let food = makeFood(start: date(2026, 1, 1), expiry: date(2026, 1, 11))

        let snapshot = FoodStatusCalculator.snapshot(for: food, referenceDate: date(2026, 1, 5), calendar: calendar)

        XCTAssertEqual(snapshot.status, .fresh)
        XCTAssertEqual(snapshot.daysRemaining, 6)
    }

    func testWatchBelowSixtyAndAboveFivePercentRemaining() {
        let food = makeFood(start: date(2026, 1, 1), expiry: date(2026, 1, 11))

        let snapshot = FoodStatusCalculator.snapshot(for: food, referenceDate: date(2026, 1, 6), calendar: calendar)

        XCTAssertEqual(snapshot.status, .watch)
        XCTAssertEqual(snapshot.daysRemaining, 5)
    }

    func testSoonAtFivePercentRemaining() {
        let food = makeFood(start: date(2026, 1, 1), expiry: date(2026, 1, 21))

        let snapshot = FoodStatusCalculator.snapshot(for: food, referenceDate: date(2026, 1, 20), calendar: calendar)

        XCTAssertEqual(snapshot.status, .soon)
        XCTAssertEqual(snapshot.daysRemaining, 1)
    }

    func testTodayAndExpiredStatuses() {
        let food = makeFood(start: date(2026, 1, 1), expiry: date(2026, 1, 10))

        XCTAssertEqual(FoodStatusCalculator.status(for: food, referenceDate: date(2026, 1, 10), calendar: calendar), .today)
        XCTAssertEqual(FoodStatusCalculator.status(for: food, referenceDate: date(2026, 1, 11), calendar: calendar), .expired)
    }

    func testConsumedAndDiscardedOverrideDateStatus() {
        let consumed = makeFood(start: date(2026, 1, 1), expiry: date(2026, 1, 1))
        consumed.consumedDate = date(2026, 1, 2)

        let discarded = makeFood(start: date(2026, 1, 1), expiry: date(2026, 1, 1))
        discarded.discardedDate = date(2026, 1, 2)

        XCTAssertEqual(FoodStatusCalculator.status(for: consumed, referenceDate: date(2026, 1, 5), calendar: calendar), .consumed)
        XCTAssertEqual(FoodStatusCalculator.status(for: discarded, referenceDate: date(2026, 1, 5), calendar: calendar), .discarded)
    }

    private func makeFood(start: Date, expiry: Date) -> FoodItem {
        FoodItem(
            name: "测试食品",
            category: .other,
            quantity: 1,
            unit: .piece,
            purchaseDate: start,
            expirationDate: expiry,
            storageLocation: .fridge
        )
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }
}
