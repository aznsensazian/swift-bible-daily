import Foundation

class BibleDataService {
    static let shared = BibleDataService()

    private var verses: [BibleVerse] = []

    private init() {
        loadVerses()
    }

    private func loadVerses() {
        guard let url = Bundle.main.url(forResource: "bible_verses", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let loaded = try? JSONDecoder().decode([BibleVerse].self, from: data) else {
            verses = BibleDataService.fallbackVerses
            return
        }
        verses = loaded
    }

    func verseForToday() -> BibleVerse {
        guard !verses.isEmpty else { return BibleDataService.fallbackVerses[0] }
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = (dayOfYear - 1) % verses.count
        return verses[index]
    }

    func verse(at index: Int) -> BibleVerse {
        guard !verses.isEmpty else { return BibleDataService.fallbackVerses[0] }
        return verses[index % verses.count]
    }

    func randomVerse() -> BibleVerse {
        guard !verses.isEmpty else { return BibleDataService.fallbackVerses[0] }
        return verses[Int.random(in: 0..<verses.count)]
    }

    var totalVerses: Int { verses.count }

    // Fallback if JSON fails to load
    static let fallbackVerses: [BibleVerse] = [
        BibleVerse(id: 1, book: "John", chapter: 3, verse: 16,
                   text: "For God so loved the world that he gave his one and only Son, that whoever believes in him shall not perish but have eternal life.")
    ]
}
