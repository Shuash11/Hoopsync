# Hoops Scoreboard Pro 🏀

A feature-rich basketball scoreboard application built with Flutter. Perfect for keeping track of games at the court, from pickup games to organized matches.

## Features

- **Live Scoreboard** — Real-time game clock and shot clock (24s/14s) with play/pause controls
- **Team Management** — Custom team names, scores (+1, +2, +3), and foul tracking
- **Quarter Progression** — Supports all quarters plus overtime periods
- **Buzzer Sounds** — Audible cues for clock expiry and quarter transitions
- **Match History** — Automatically saves completed games with quarter-by-quarter breakdowns
- **Pre-game Setup** — Configure team names and quarter duration (1–12 minutes)
- **Dark Theme** — Basketball-themed dark UI for easy reading in any environment
- **Persistence** — All match data stored locally via SQLite

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x or later)
- Dart (included with Flutter)

### Installation

1. Clone this repository:
   ```sh
   git clone https://github.com/Shuash11/Hoopsync
   cd project
   ```

2. Install dependencies:
   ```sh
   flutter pub get
   ```

3. Run the app:
   ```sh
   flutter run
   ```

### Building for Release

- **Android:** `flutter build apk`
- **iOS:** `flutter build ios`
- **Web:** `flutter build web`
- **Windows:** `flutter build windows`
- **Linux:** `flutter build linux`
- **macOS:** `flutter build macos`

## Project Structure

```
lib/
├── main.dart                     # App entry point
├── models/
│   ├── match.dart                # Match/game state model
│   ├── quarter_data.dart         # Per-quarter stats model
│   └── team.dart                 # Team model (name, score, fouls)
├── screens/
│   ├── home_screen.dart          # Match history dashboard
│   ├── scoreboard_screen.dart    # Live game scoreboard
│   ├── post_game_screen.dart     # Final results & summary
│   └── settings_screen.dart      # Pre-game configuration
├── services/
│   └── database_service.dart     # SQLite persistence layer
├── utils/
│   ├── constants.dart            # App colors and constants
│   └── theme.dart                # Dark basketball theme
└── widgets/
    ├── control_buttons.dart      # Game control buttons
    ├── score_display.dart        # Large score display widget
    ├── team_card.dart            # Team scoreboard card
    └── timer_display.dart        # Clock display widget
assets/
├── icon/
│   ├── app_icon.png              # App launcher icon
│   └── basketball_logo.svg       # Source logo artwork
└── sounds/
    ├── buzzer.mp3                # Game clock buzzer sound
    └── buzzer_quarter.mp3        # Shot clock buzzer sound
```

## Tech Stack

| Package | Purpose |
|---|---|
| [Flutter](https://flutter.dev) | Cross-platform UI framework |
| [sqflite](https://pub.dev/packages/sqflite) | Local SQLite database |
| [audioplayers](https://pub.dev/packages/audioplayers) | Buzzer sound effects |
| [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) | App icon generation |

## How to Use

1. **Start a game** — Tap the **+** button on the home screen to open settings
2. **Configure** — Enter team names and select quarter duration
3. **Play** — Use the scoreboard controls to manage the game clock, scoring, and fouls
4. **Review** — After the final buzzer, view the complete game summary
5. **History** — Access past games from the home screen dashboard

## License

This project is for personal and educational use.
