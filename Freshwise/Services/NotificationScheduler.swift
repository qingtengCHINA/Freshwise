import Foundation
import UserNotifications

final class NotificationScheduler {
    static let shared = NotificationScheduler()

    private let center: UNUserNotificationCenter
    private let calendar: Calendar

    init(center: UNUserNotificationCenter = .current(), calendar: Calendar = .current) {
        self.center = center
        self.calendar = calendar
    }

    func requestAuthorizationIfNeeded() async {
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .notDetermined else { return }

        do {
            _ = try await center.requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            // Authorization is optional; the app remains useful without notifications.
        }
    }

    @MainActor
    func rescheduleNotifications(for food: FoodItem, referenceDate: Date = .now) async {
        let payload = FoodNotificationPayload(food: food)
        await rescheduleNotifications(for: payload, referenceDate: referenceDate)
    }

    func rescheduleNotifications(for food: FoodNotificationPayload, referenceDate: Date = .now) async {
        await cancelNotifications(foodID: food.id)

        guard food.reminderEnabled else { return }
        guard food.consumedDate == nil, food.discardedDate == nil else { return }

        let today = calendar.startOfDay(for: referenceDate)
        let expirationDay = calendar.startOfDay(for: food.expirationDate)
        if expirationDay < today {
            await scheduleImmediateExpiredReminder(for: food, referenceDate: referenceDate)
            return
        }

        let offsets = [-3, -1, 0, 1]
        var usedDays = Set<String>()

        for offset in offsets {
            guard let fireDate = notificationDate(for: food.expirationDate, offsetDays: offset, referenceDate: referenceDate) else {
                continue
            }

            let dayKey = Self.dayKey(for: fireDate, calendar: calendar)
            guard usedDays.insert(dayKey).inserted else { continue }

            let content = UNMutableNotificationContent()
            content.title = title(for: offset)
            content.body = body(for: food, offset: offset)
            content.sound = .default
            content.userInfo = ["foodId": food.id.uuidString]

            let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: notificationIdentifier(foodID: food.id, dayKey: dayKey),
                content: content,
                trigger: trigger
            )

            do {
                try await center.add(request)
            } catch {
                continue
            }
        }
    }

    @MainActor
    func cancelNotifications(for food: FoodItem) async {
        await cancelNotifications(foodID: food.id)
    }

    func cancelNotifications(foodIDs: [UUID]) async {
        for foodID in foodIDs {
            await cancelNotifications(foodID: foodID)
        }
    }

    func cancelNotifications(foodID: UUID) async {
        let prefix = "food-\(foodID.uuidString)-"
        let identifiers = await center.pendingNotificationRequests()
            .map(\.identifier)
            .filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    private func notificationDate(for expirationDate: Date, offsetDays: Int, referenceDate: Date) -> Date? {
        let expirationDay = calendar.startOfDay(for: expirationDate)
        guard let targetDay = calendar.date(byAdding: .day, value: offsetDays, to: expirationDay) else { return nil }
        var components = calendar.dateComponents([.year, .month, .day], from: targetDay)
        components.hour = 9
        components.minute = 0

        guard var targetDate = calendar.date(from: components) else { return nil }
        if calendar.isDate(targetDate, inSameDayAs: referenceDate), targetDate < referenceDate {
            targetDate = referenceDate.addingTimeInterval(60)
        }
        return targetDate > referenceDate ? targetDate : nil
    }

    private func scheduleImmediateExpiredReminder(for food: FoodNotificationPayload, referenceDate: Date) async {
        let fireDate = referenceDate.addingTimeInterval(60)
        let dayKey = Self.dayKey(for: fireDate, calendar: calendar)

        let content = UNMutableNotificationContent()
        content.title = title(for: 1)
        content.body = body(for: food, offset: 1)
        content.sound = .default
        content.userInfo = ["foodId": food.id.uuidString]

        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: notificationIdentifier(foodID: food.id, dayKey: dayKey),
            content: content,
            trigger: trigger
        )

        do {
            try await center.add(request)
        } catch {
            return
        }
    }

    private func title(for offset: Int) -> String {
        switch offset {
        case -3: AppLocalizer.string("还有 3 天到期")
        case -1: AppLocalizer.string("明天到期")
        case 0: AppLocalizer.string("今天到期")
        default: AppLocalizer.string("已过期提醒")
        }
    }

    private func body(for food: FoodNotificationPayload, offset: Int) -> String {
        switch offset {
        case -3: AppLocalizer.format("%@ 快到保鲜期限了，可以提前安排。", food.name)
        case -1: AppLocalizer.format("%@ 明天到期，建议优先处理。", food.name)
        case 0: AppLocalizer.format("%@ 今天到期，请检查外观、气味和包装说明。", food.name)
        default: AppLocalizer.format("%@ 已超过建议期限，请谨慎判断是否丢弃。", food.name)
        }
    }

    private func notificationIdentifier(foodID: UUID, dayKey: String) -> String {
        "food-\(foodID.uuidString)-\(dayKey)"
    }

    private static func dayKey(for date: Date, calendar: Calendar) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(components.year ?? 0)\(components.month ?? 0)\(components.day ?? 0)"
    }
}

struct FoodNotificationPayload: Sendable {
    let id: UUID
    let name: String
    let expirationDate: Date
    let reminderEnabled: Bool
    let consumedDate: Date?
    let discardedDate: Date?

    @MainActor
    init(food: FoodItem) {
        id = food.id
        name = food.name
        expirationDate = food.expirationDate
        reminderEnabled = food.reminderEnabled
        consumedDate = food.consumedDate
        discardedDate = food.discardedDate
    }
}
