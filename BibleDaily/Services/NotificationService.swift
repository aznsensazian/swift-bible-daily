import UserNotifications
import Foundation

class NotificationService {
    static let shared = NotificationService()

    private let settingsKey = "notificationSettings"
    private let notificationIdentifierPrefix = "BibleDaily_"

    private init() {}

    var settings: NotificationSettings {
        get {
            if let data = UserDefaults.standard.data(forKey: settingsKey),
               let decoded = try? JSONDecoder().decode(NotificationSettings.self, from: data) {
                return decoded
            }
            return .defaultSettings
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: settingsKey)
            }
        }
    }

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .badge, .sound]
        ) { [weak self] granted, error in
            guard granted else { return }
            DispatchQueue.main.async {
                self?.scheduleNotifications()
            }
        }
    }

    func scheduleNotifications() {
        cancelAllNotifications()
        guard settings.isEnabled else { return }

        let center = UNUserNotificationCenter.current()

        // Schedule 7 days of notifications
        for dayOffset in 0..<7 {
            guard let date = nextFireDate(dayOffset: dayOffset) else { continue }
            let verseIndex = verseIndexForDate(date)
            let verse = BibleDataService.shared.verse(at: verseIndex)

            let content = UNMutableNotificationContent()
            content.title = "Today's Bible Verse"
            content.subtitle = verse.reference
            content.body = verse.text
            content.sound = .default
            content.userInfo = [
                "verseText": verse.text,
                "reference": verse.spokenText,
                "verseId": verse.id
            ]

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: date
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let identifier = "\(notificationIdentifierPrefix)\(dayOffset)"
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

            center.add(request) { error in
                if let error = error {
                    print("Notification scheduling error: \(error)")
                }
            }
        }
    }

    func cancelAllNotifications() {
        let identifiers = (0..<30).map { "\(notificationIdentifierPrefix)\($0)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    private func nextFireDate(dayOffset: Int) -> Date? {
        var components = DateComponents()
        components.hour = settings.hour
        components.minute = settings.minute

        guard let base = Calendar.current.nextDate(
            after: Date(),
            matching: components,
            matchingPolicy: .nextTime
        ) else { return nil }

        let target = Calendar.current.date(byAdding: .day, value: dayOffset, to: base) ?? base

        switch settings.repeatMode {
        case .daily:
            return target
        case .weekdays:
            let weekday = Calendar.current.component(.weekday, from: target)
            return (weekday >= 2 && weekday <= 6) ? target : nil
        case .weekends:
            let weekday = Calendar.current.component(.weekday, from: target)
            return (weekday == 1 || weekday == 7) ? target : nil
        }
    }

    private func verseIndexForDate(_ date: Date) -> Int {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        return (dayOfYear - 1) % BibleDataService.shared.totalVerses
    }
}
