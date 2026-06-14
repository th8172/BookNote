import Foundation
import UserNotifications

/// 매일 지정한 시간에 독서 리마인더 로컬 알림을 보내는 매니저.
final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    private let identifier = "booknote.daily.reminder"
    private let center = UNUserNotificationCenter.current()

    /// 알림 권한 요청. 결과를 메인 스레드에서 콜백.
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    /// 매일 hour:minute 에 반복되는 알림 등록. (기존 알림은 교체)
    func scheduleDaily(hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = "📖 오늘의 독서"
        content.body = "한 페이지라도 읽고 기록을 남겨볼까요?"
        content.sound = .default

        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        center.add(request)
    }

    /// 등록된 일일 알림 취소.
    func cancel() {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
