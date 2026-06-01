# World Cup 2026 — Flutter App

A cross-platform (Android / iOS) FIFA World Cup 2026 companion app built with **Flutter**, featuring fixtures, live scores, standings, top scorers, and a knockout bracket.

It talks to a companion **Spring Boot caching backend** rather than calling the football data API directly — keeping the API key server-side and shielding the upstream rate limit.

```
Flutter app  -->  Spring Boot backend (cache)  -->  football-data.org v4
```

## Features

The app is organised into five tabs via a Material 3 bottom navigation bar:

- **Today** — matches happening today, a live section (with a red `LIVE` badge) when games are in play, and upcoming fixtures grouped by date. Auto-refreshes every 30 s and supports pull-to-refresh.
- **Fixtures** — the full tournament schedule, grouped by group/stage, with horizontal filter chips to jump to any group (A–L).
- **Teams** — all 48 teams; tap one to see its fixtures on a detail page.
- **Stats** — two sub-tabs: the group standings tables (with qualification highlighting) and the top-scorers leaderboard.
- **Knockout** — the bracket, shown as a vertical round-by-round list in portrait and as a horizontal tree when the device is rotated to landscape.

## Tech stack

- **Flutter** (Dart) — single codebase for Android and iOS
- **Material 3** dark theme with a gradient background
- **http** — networking
- **flutter_svg** — rendering SVG team crests/flags at a uniform size
- **intl** — date/time formatting

## Architecture notes

- **Models** (`lib/models/`) deserialize the backend JSON into Dart objects. Team references are nullable to handle knockout fixtures, where the teams are `TBD` until the group stage finishes.
- **Service layer** (`lib/services/world_cup_service.dart`) wraps the backend endpoints (`/matches`, `/standings`, `/scorers`, `/live`).
- **Screens** (`lib/screens/`) are composed of small, reusable widgets (e.g. a shared `MatchCard` and `TeamCrest` used across multiple tabs).
- An `IndexedStack` keeps each tab alive, so switching tabs preserves scroll position and avoids re-fetching.

```
lib/
├── main.dart
├── models/          # Match, Team, Score, StandingGroup, Scorer
├── services/        # WorldCupService — backend calls
└── screens/         # home_shell, fixtures, teams, standings, scorers, stats, bracket, game_of_day
```

## Getting started

### Prerequisites

- Flutter SDK
- An Android emulator or device (and the companion backend running)

### Backend URL

The backend address is set in `lib/services/world_cup_service.dart`:

```dart
static const String baseUrl = 'http://10.0.2.2:8080/api/wc';
```

`10.0.2.2` is how the Android emulator reaches `localhost` on the host machine. For a physical device or production, point this at your deployed backend (e.g. `https://backend.stimmi.dev/api/wc`).

> The Android debug build allows cleartext HTTP (`android:usesCleartextTraffic="true"` in the manifest) so it can reach the local backend over plain HTTP during development. Production talks to the backend over HTTPS.

### Run

```bash
flutter pub get
flutter run
```

## Notes

- Live scores, standings, and top scorers populate once the tournament begins (11 June 2026); before then those views show their empty states.
- iOS builds require macOS with Xcode; the app code is fully cross-platform.