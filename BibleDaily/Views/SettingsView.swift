import SwiftUI
import AVFoundation

struct SettingsView: View {
    @State private var settings = NotificationService.shared.settings
    @ObservedObject private var speech = SpeechService.shared

    @State private var showSavedBanner = false

    var body: some View {
        NavigationView {
            Form {
                // Notification Toggle
                Section {
                    Toggle(isOn: $settings.isEnabled) {
                        Label("Daily Notifications", systemImage: "bell.badge.fill")
                    }
                    .tint(.indigo)
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("Receive a daily Bible verse notification at your scheduled time.")
                }

                // Schedule
                if settings.isEnabled {
                    Section {
                        DatePicker(
                            "Notification Time",
                            selection: Binding(
                                get: {
                                    Calendar.current.date(
                                        bySettingHour: settings.hour,
                                        minute: settings.minute,
                                        second: 0,
                                        of: Date()
                                    ) ?? Date()
                                },
                                set: { newDate in
                                    settings.hour = Calendar.current.component(.hour, from: newDate)
                                    settings.minute = Calendar.current.component(.minute, from: newDate)
                                }
                            ),
                            displayedComponents: .hourAndMinute
                        )
                        .labelsHidden()
                        .frame(maxWidth: .infinity, alignment: .center)

                        Picker("Repeat", selection: $settings.repeatMode) {
                            ForEach(NotificationSettings.RepeatMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                    } header: {
                        Text("Schedule")
                    }
                }

                // Speech Settings
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Reading Speed")
                            Spacer()
                            Text(speedLabel)
                                .foregroundColor(.secondary)
                        }
                        Slider(
                            value: $speech.speechRate,
                            in: AVSpeechUtteranceMinimumSpeechRate...AVSpeechUtteranceMaximumSpeechRate,
                            step: 0.02
                        )
                        .accentColor(.indigo)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Voice Pitch")
                            Spacer()
                            Text(String(format: "%.1f", speech.pitch))
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $speech.pitch, in: 0.5...2.0, step: 0.1)
                            .accentColor(.indigo)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Volume")
                            Spacer()
                            Text(String(format: "%.0f%%", speech.volume * 100))
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $speech.volume, in: 0.1...1.0, step: 0.05)
                            .accentColor(.indigo)
                    }
                } header: {
                    Text("Voice Settings")
                }

                // Voice picker
                Section {
                    Picker("Voice", selection: $speech.voiceIdentifier) {
                        Text("Default (English)").tag("")
                        ForEach(speech.availableVoices, id: \.identifier) { voice in
                            Text("\(voice.name) (\(voice.language))")
                                .tag(voice.identifier)
                        }
                    }
                } header: {
                    Text("Select Voice")
                }

                // Preview speech
                Section {
                    Button {
                        let preview = BibleDataService.shared.verseForToday()
                        speech.speakVerse(preview)
                    } label: {
                        Label("Preview Today's Verse", systemImage: "waveform.and.mic")
                            .foregroundColor(.indigo)
                    }

                    if speech.isSpeaking {
                        Button {
                            speech.stop()
                        } label: {
                            Label("Stop Preview", systemImage: "stop.fill")
                                .foregroundColor(.red)
                        }
                    }
                } header: {
                    Text("Preview")
                }

                // Save
                Section {
                    Button {
                        saveSettings()
                    } label: {
                        Text("Save & Apply Settings")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundColor(.white)
                            .padding(.vertical, 4)
                    }
                    .listRowBackground(Color.indigo)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .overlay(alignment: .top) {
                if showSavedBanner {
                    savedBanner
                }
            }
        }
    }

    private var speedLabel: String {
        let defaultRate = AVSpeechUtteranceDefaultSpeechRate
        if speech.speechRate < defaultRate - 0.05 { return "Slow" }
        if speech.speechRate > defaultRate + 0.05 { return "Fast" }
        return "Normal"
    }

    private func saveSettings() {
        NotificationService.shared.settings = settings
        NotificationService.shared.scheduleNotifications()
        withAnimation {
            showSavedBanner = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation {
                showSavedBanner = false
            }
        }
    }

    private var savedBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
            Text("Settings saved!")
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .cornerRadius(12)
        .shadow(radius: 8)
        .padding(.top, 8)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}
