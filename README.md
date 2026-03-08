# Bible Daily — iOS App

An iPhone app that delivers a daily Bible verse, reads it aloud, and lets you customize your schedule.

## Features

- **Daily Verse Notification** — Receive a push notification each day with a Bible verse
- **Text-to-Speech Playback** — Tap play to hear the verse read aloud (AVSpeechSynthesizer)
- **365 Verses** — One verse per day of the year (NIV-style)
- **Schedule Settings** — Pick your notification time (any hour/minute)
- **Repeat Mode** — Daily, Weekdays Only, or Weekends Only
- **Voice Settings** — Adjust reading speed, pitch, volume, and choose from available English voices
- **Browse Verses** — Search and browse all verses by book, reference, or keyword
- **Share** — Share any verse as text

## Project Structure

```
BibleDaily/
├── App/
│   └── BibleDailyApp.swift        # App entry point + AppDelegate (notification handling)
├── Models/
│   └── BibleVerse.swift           # BibleVerse model + NotificationSettings
├── Views/
│   ├── ContentView.swift          # Root tab view
│   ├── HomeView.swift             # Today's verse + audio controls
│   ├── BrowseView.swift           # Searchable verse list
│   └── SettingsView.swift         # Notification schedule + voice settings
├── Services/
│   ├── BibleDataService.swift     # Loads verses from JSON, provides day-based lookup
│   ├── SpeechService.swift        # AVSpeechSynthesizer wrapper (play/pause/stop)
│   └── NotificationService.swift  # UNUserNotificationCenter scheduling
└── Resources/
    └── bible_verses.json          # 365 Bible verses
```

## Requirements

- Xcode 15+
- iOS 16.0+
- Swift 5.9+

## Setup

1. Open `BibleDaily.xcodeproj` in Xcode
2. Select your development team under **Signing & Capabilities**
3. Update `PRODUCT_BUNDLE_IDENTIFIER` to your unique bundle ID
4. Build and run on a real device (notifications require a real device)

## Permissions

- **Notifications** — Required for daily verse reminders
- **Audio Playback** — Required for text-to-speech (AVAudioSession `.playback` category)

## How It Works

### Notifications
`NotificationService` schedules 7 days of `UNCalendarNotificationTrigger` notifications at a time.
Each notification carries the verse text and reference in its `userInfo`. Tapping the notification
launches the app and immediately speaks the verse via `SpeechService`.

### Text-to-Speech
`SpeechService` wraps `AVSpeechSynthesizer`. The audio session is set to `.playback` with
`.duckOthers` so the verse plays clearly over or alongside other audio.

### Verse Selection
`BibleDataService` picks today's verse by mapping the day-of-year to the 365-entry JSON array.
The Browse tab exposes all verses with live search.

## Bible Text Note

The verses included are drawn from the New International Version (NIV).
The NIV is a copyrighted translation owned by Biblica. For App Store distribution,
you will need a license from [Biblica](https://www.biblica.com/resources/licensing/).
For personal/development use the included verses are provided as a working sample.
