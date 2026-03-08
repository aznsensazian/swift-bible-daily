import SwiftUI

struct BrowseView: View {
    @StateObject private var speech = SpeechService.shared
    @State private var searchText = ""
    @State private var selectedVerse: BibleVerse?

    // Curated list pulled from the JSON at runtime
    private var allVerses: [BibleVerse] {
        (0..<BibleDataService.shared.totalVerses).map {
            BibleDataService.shared.verse(at: $0)
        }
    }

    private var filtered: [BibleVerse] {
        if searchText.isEmpty { return allVerses }
        return allVerses.filter {
            $0.text.localizedCaseInsensitiveContains(searchText) ||
            $0.reference.localizedCaseInsensitiveContains(searchText) ||
            $0.book.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(filtered) { verse in
                    VerseRowView(verse: verse) {
                        selectedVerse = verse
                    }
                }
            }
            .listStyle(.insetGrouped)
            .searchable(text: $searchText, prompt: "Search verses, books…")
            .navigationTitle("Bible Verses")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(item: $selectedVerse) { verse in
            VerseDetailView(verse: verse)
        }
    }
}

struct VerseRowView: View {
    let verse: BibleVerse
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 6) {
                Text(verse.reference)
                    .font(.headline)
                    .foregroundColor(.indigo)
                Text(verse.text)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .lineLimit(2)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}

struct VerseDetailView: View {
    let verse: BibleVerse
    @ObservedObject private var speech = SpeechService.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Reference badge
                    Text(verse.reference)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.indigo)
                        .cornerRadius(12)

                    // Verse text
                    Text("\"\(verse.text)\"")
                        .font(.title3)
                        .fontWeight(.medium)
                        .lineSpacing(8)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    // Audio controls
                    AudioControlView(verse: verse)

                    Spacer()
                }
                .padding(.top, 32)
            }
            .navigationTitle("Verse")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        speech.stop()
                        dismiss()
                    }
                }
            }
        }
    }
}
