import SwiftUI
import AVFoundation

struct HomeView: View {
    @StateObject private var speech = SpeechService.shared
    @State private var verse: BibleVerse = BibleDataService.shared.verseForToday()
    @State private var showShareSheet = false

    private let gradient = LinearGradient(
        colors: [Color.indigo.opacity(0.8), Color.purple.opacity(0.6)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Header Card
                        VStack(spacing: 8) {
                            Text(todayDateString)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.white.opacity(0.8))
                                .textCase(.uppercase)
                                .tracking(2)

                            Text("Verse of the Day")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                        .background(gradient)
                        .cornerRadius(20)
                        .padding(.horizontal)

                        // Verse Card
                        VStack(alignment: .leading, spacing: 16) {
                            Text("\"\(verse.text)\"")
                                .font(.title3)
                                .fontWeight(.medium)
                                .lineSpacing(6)
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.leading)

                            HStack {
                                Rectangle()
                                    .fill(Color.indigo)
                                    .frame(width: 3)
                                Text(verse.reference)
                                    .font(.headline)
                                    .foregroundColor(.indigo)
                                    .fontWeight(.semibold)
                            }
                        }
                        .padding(24)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
                        .padding(.horizontal)

                        // Audio Controls
                        AudioControlView(verse: verse)

                        // Action Buttons
                        HStack(spacing: 16) {
                            Button {
                                verse = BibleDataService.shared.randomVerse()
                                speech.stop()
                            } label: {
                                Label("New Verse", systemImage: "shuffle")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.indigo.opacity(0.12))
                                    .foregroundColor(.indigo)
                                    .cornerRadius(12)
                            }

                            Button {
                                showShareSheet = true
                            } label: {
                                Label("Share", systemImage: "square.and.arrow.up")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.purple.opacity(0.12))
                                    .foregroundColor(.purple)
                                    .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)

                        Spacer(minLength: 20)
                    }
                    .padding(.top, 16)
                }
            }
            .navigationTitle("Bible Daily")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [verse.fullText])
        }
    }

    private var todayDateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: Date())
    }
}

struct AudioControlView: View {
    let verse: BibleVerse
    @ObservedObject private var speech = SpeechService.shared

    var body: some View {
        VStack(spacing: 14) {
            Text("Listen to This Verse")
                .font(.headline)
                .foregroundColor(.secondary)

            HStack(spacing: 32) {
                // Stop button
                Button {
                    speech.stop()
                } label: {
                    Image(systemName: "stop.fill")
                        .font(.title2)
                        .foregroundColor(speech.isSpeaking ? .red : .gray)
                }
                .disabled(!speech.isSpeaking)

                // Play / Pause button
                Button {
                    if speech.isSpeaking && !speech.isPaused {
                        speech.pause()
                    } else if speech.isPaused {
                        speech.resume()
                    } else {
                        speech.speakVerse(verse)
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.indigo)
                            .frame(width: 68, height: 68)
                        Image(systemName: speech.isSpeaking && !speech.isPaused ? "pause.fill" : "play.fill")
                            .font(.title)
                            .foregroundColor(.white)
                    }
                }
                .shadow(color: .indigo.opacity(0.4), radius: 10, x: 0, y: 4)

                // Replay button
                Button {
                    speech.stop()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        speech.speakVerse(verse)
                    }
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title2)
                        .foregroundColor(.indigo)
                }
            }

            if speech.isSpeaking {
                Label(speech.isPaused ? "Paused" : "Speaking...", systemImage: speech.isPaused ? "pause.circle" : "waveform")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .animation(.easeInOut, value: speech.isPaused)
            }
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
        .padding(.horizontal)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
