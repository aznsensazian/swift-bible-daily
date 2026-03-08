import Foundation

struct BibleVerse: Codable, Identifiable {
    let id: Int
    let book: String
    let chapter: Int
    let verse: Int
    let text: String

    var reference: String {
        "\(book) \(chapter):\(verse)"
    }

    var fullText: String {
        "\(reference) — \(text)"
    }

    var spokenText: String {
        "\(book), chapter \(chapter), verse \(verse). \(text)"
    }
}

struct NotificationSettings: Codable {
    var hour: Int
    var minute: Int
    var isEnabled: Bool
    var repeatMode: RepeatMode

    enum RepeatMode: String, Codable, CaseIterable, Identifiable {
        case daily = "Daily"
        case weekdays = "Weekdays Only"
        case weekends = "Weekends Only"

        var id: String { rawValue }
    }

    static var defaultSettings: NotificationSettings {
        NotificationSettings(hour: 8, minute: 0, isEnabled: true, repeatMode: .daily)
    }
}
