<p align="center">
  <img src="assets/images/ratelio_logo.png" alt="Ratelio Logo" width="112" />
</p>

<h1 align="center">Ratelio</h1>

<p align="center">
  A clean, local-first currency converter built with Flutter — featuring real reference exchange rates, interactive historical charts, PDF report exports, a customizable watchlist, and full offline caching.
</p>

<p align="center">
  <a href="https://github.com/Sabithulla-16/Currency-Converter/releases/latest">
    <img src="https://img.shields.io/badge/Release-v1.0.0-0891B2?style=flat-square" alt="Release v1.0.0" />
  </a>
  <img src="https://img.shields.io/badge/Flutter-3.41-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.41" />
  <img src="https://img.shields.io/badge/Dart-3.11-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart 3.11" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Web-16A34A?style=flat-square" alt="Platforms" />
  <img src="https://img.shields.io/badge/Storage-Drift%20SQLite-202B36?style=flat-square" alt="Drift SQLite" />
  <img src="https://img.shields.io/badge/Data-Frankfurter%20API%20v2-0891B2?style=flat-square" alt="Frankfurter API v2" />
</p>

---

## About

**Ratelio** is designed as a fast, lightweight fintech utility with a **Graphite & Cyan** visual identity across both Light and Dark themes. All preferences, favorites, watchlists, and cached exchange rates stay on the user's device — no account, backend, or cloud sync required.

### Key Features

- **Instant Currency Converter** — Enter any decimal or large amount, swap currencies with one tap, copy or share formatted conversion details, and view honest rate publication date vs. cache status (`Updated`, `Cached`, `Offline`).
- **Shared Currency Selector** — Search by currency name, ISO code, or country keywords. Star any currency to build your own **Favorites** list (starts empty), plus **Recently Used** and **All Currencies**.
- **Interactive Rate Charts** — Explore historical reference rates across `1W`, `1M`, `3M`, `1Y`, `5Y`, and `MAX` ranges with touch inspection, `START` / `HIGH` / `LOW` stats, race-free loading indicators, and no fabricated weekend/holiday values.
- **Direct PDF History Export** — Export the currently selected chart range as a branded Ratelio PDF report containing summary statistics and the full historical observations table, saved directly to `Downloads`.
- **Custom Watchlist** — Starts empty so you add only the pairs you care about. Includes sparkline trendlines, percentage change against the previous available observation, drag-to-reorder, and remove mode.
- **Theme & Preferences** — Light, Dark, and System theme modes, configurable default currencies, display precision (`2`, `3`, `4`, or `6` decimal places while keeping full internal precision), and one-tap **Clear saved data**.
- **Offline-First Caching** — Continues working offline using the latest saved Drift SQLite rates, always distinguishing cached reference dates from fresh fetches.
- **Smart Navigation & Splash** — Clean 2-second Ratelio splash screen and Android back-button handling that returns to **Convert** from any other tab.

---

## Architecture

Ratelio follows a lightweight, local-first layered architecture:

```mermaid
flowchart TD
    UI["Presentation Layer (lib/screens, lib/widgets)\nConverter | Chart | Watchlist | Settings | Currency Selector"]
    State["State Management (lib/state/app_state.dart)\nChangeNotifier + Request ID Guards + Connectivity Listener"]
    API["Network Service (lib/services/frankfurter_api.dart)\nFrankfurter API v2 (UTF-8 HTTP Client)"]
    PDF["PDF Export Service (lib/services/chart_pdf_exporter.dart)\nDirect Save via pdf_saver_io (Android/Desktop) & pdf_saver_web (Web)"]
    DB["Local Persistence (lib/data/app_database.dart)\nDrift SQLite (drift_flutter + sqlite3.wasm on Web)"]

    UI --> State
    UI --> PDF
    State --> API
    State --> DB
    API -->|"Fresh reference rates"| DB
    DB -->|"Cached / offline fallback"| State
```

### Project Structure

```text
lib/
├── data/
│   └── app_database.dart           # Drift SQLite schema & queries
├── models/
│   ├── currency.dart               # Currency metadata, flags & search keywords
│   ├── rate_observation.dart       # Rates, snapshots, CacheStatus & TimeRange
│   └── watchlist_pair.dart         # Watchlist item & % change calculation
├── screens/
│   ├── converter_screen.dart       # Screen 01: Converter (Home)
│   ├── currency_selector_screen.dart # Screen 02: Shared Currency Selector
│   ├── rate_chart_screen.dart      # Screen 03: Historical Rate Chart + PDF Export
│   ├── watchlist_screen.dart       # Screen 04: Watchlist + Edit Mode
│   ├── settings_screen.dart        # Screen 05: Theme, Defaults, Precision & Clear Data
│   └── splash_screen.dart          # 2-second Ratelio splash screen
├── services/
│   ├── frankfurter_api.dart        # Frankfurter API v2 client
│   ├── chart_pdf_exporter.dart     # Branded PDF report builder
│   ├── pdf_saver.dart              # Conditional platform saver entrypoint
│   ├── pdf_saver_io.dart           # Direct save to Downloads on Android/Desktop
│   ├── pdf_saver_web.dart          # Direct browser Blob download on Web
│   └── pdf_saver_stub.dart         # Fallback stub
├── state/
│   └── app_state.dart              # App-wide ChangeNotifier controller
├── theme/
│   └── ratelio_theme.dart          # Graphite & Cyan Light/Dark ThemeData
├── utils/
│   └── formatters.dart             # Amount, rate precision, date & % formatters
├── widgets/
│   ├── app_bottom_nav.dart         # 4-tab bottom navigation bar
│   ├── currency_flag.dart          # Flag emojis + globe fallback for non-country codes
│   ├── ratelio_logo.dart           # Light/Dark transparent logo widget
│   ├── rate_status_badge.dart      # Updated / Cached / Offline badge
│   ├── skeleton_box.dart           # Pulsing loading skeleton placeholder
│   └── sparkline.dart              # Mini trendline CustomPainter
└── main.dart                       # App entrypoint, SplashGate & PopScope navigation
```

---

## Design System

Built with the **Graphite & Cyan** palette and **Inter** typography (`tabularFigures()` on all numbers). See [DESIGN.md](DESIGN.md) and [SPEC.md](SPEC.md) for the complete tokens and specification.

| Role | Light Theme | Dark Theme |
|---|---|---|
| Background | `#F4F6F8` | `#101820` |
| Surface | `#FFFFFF` | `#1B2732` |
| Primary Cyan | `#0891B2` | `#22B8D1` |
| Secondary Cyan | `#CFFAFE` | `#164653` |
| Primary Text | `#202B36` | `#F1F5F9` |
| Secondary Text | `#718096` | `#9BAAB8` |
| Border | `#E2E8F0` | `#344452` |
| Positive / Negative | `#16A34A` / `#DC2626` | `#34D399` / `#FB7185` |

---

## Download APKs

Download the latest Android release APKs from the [Releases](https://github.com/Sabithulla-16/Currency-Converter/releases/latest) page:

| Architecture | File | Size | Best For |
|---|---|---|---|
| **ARM64** *(recommended)* | `app-arm64-v8a-release.apk` | ~20.9 MB | Modern Android phones |
| **ARMv7** | `app-armeabi-v7a-release.apk` | ~18.9 MB | Older 32-bit Android devices |
| **x86_64** | `app-x86_64-release.apk` | ~22.3 MB | Emulators & Chromebooks |

---

## Build Locally

```bash
# Install dependencies
flutter pub get

# Static analysis & unit/widget tests
flutter analyze
flutter test

# Run on Web (Chrome)
flutter run -d chrome

# Build split-per-ABI Android release APKs
flutter build apk --release --split-per-abi
```

*(Exchange rate data provided by the [Frankfurter API](https://frankfurter.dev). Reference rates are informational and not live bank/exchange quotes.)*
