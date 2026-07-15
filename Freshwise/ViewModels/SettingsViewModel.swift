import Foundation
import Observation
import UserNotifications

@Observable
@MainActor
final class SettingsViewModel {
    var notificationStatusText = AppLocalizer.string("读取中")
    var message: String?

    func loadNotificationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationStatusText = title(for: settings.authorizationStatus)
    }

    func requestNotificationAuthorization() async {
        do {
            _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            await loadNotificationStatus()
        } catch {
            message = "\(AppLocalizer.string("通知授权失败"))：\(error.localizedDescription)"
        }
    }

    private func title(for status: UNAuthorizationStatus) -> String {
        switch status {
        case .authorized: AppLocalizer.string("已开启")
        case .denied: AppLocalizer.string("已拒绝")
        case .notDetermined: AppLocalizer.string("未询问")
        case .provisional: AppLocalizer.string("临时授权")
        case .ephemeral: AppLocalizer.string("临时会话")
        @unknown default: AppLocalizer.string("未知")
        }
    }
}
