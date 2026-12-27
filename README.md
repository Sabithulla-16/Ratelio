<p align="center">
  <img src="assets/images/ratelio_logo.png" alt="Ratelio Logo" width="112" />
</p>

<h1 align="center">Ratelio</h1>

<p align="center">
  A clean, local-first currency converter built with Flutter â€” featuring real reference exchange rates, interactive historical charts, PDF report exports, a customizable watchlist, and full offline caching.
</p>

<p align="center">
  <a href="https://github.com/Sabithulla-16/Ratelio/releases/latest">
    <img src="https://img.shields.io/badge/Release-v1.0.0-0891B2?style=flat-square" alt="Release v1.0.0" />
  </a>
  <img src="https://img.shields.io/badge/Flutter-3.41-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.41" />
  <img src="https://img.shields.io/badge/Dart-3.11-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart 3.11" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Web-16A34A?style=flat-square" alt="Platforms" />
  <img src="https://img.shields.io/badge/Storage-Drift%20SQLite-202B36?style=flat-square" alt="Drift SQLite" />
  <img src="https://img.shields.io/badge/Data-Frankfurter%20API%20v2-0891B2?style=flat-square" alt="Frankfurter API v2" />
</p>

<p align="center">
  <a href="https://github.com/Sabithulla-16/Ratelio/releases/latest">
    <img src="https://img.shields.io/badge/â¬‡_Download_Latest_APK-Ratelio_v1.0.0-0891B2?style=for-the-badge&logo=android&logoColor=white" alt="Download Ratelio APK" />
  </a>
</p>

---

## About

**Ratelio** is designed as a fast, lightweight fintech utility supporting both Light and Dark themes (plus System mode). All preferences, favorites, watchlists, and cached exchange rates stay entirely on the user's device â€” no account, backend, or cloud sync required.

### Key Features

- **Instant Currency Converter** â€” Enter any decimal or large amount, swap currencies with one tap, copy or share formatted conversion details, and view rate publication date vs. cache status (`Updated`, `Cached`, `Offline`).
- **Shared Currency Selector** â€” Search by currency name, ISO code, or country keywords. Star any currency to build your own **Favorites** list (starts empty), plus **Recently Used** and **All Currencies**.
- **Interactive Rate Charts** â€” Explore historical reference rates across `1W`, `1M`, `3M`, `1Y`, `5Y`, and `MAX` ranges with touch inspection, `START` / `HIGH` / `LOW` stats, race-free loading indicators, and no fabricated weekend/holiday values.
- **Direct PDF History Export** â€” Export the currently selected chart range as a branded Ratelio PDF report containing summary statistics and the full historical observations table, saved directly to `Downloads`.
- **Custom Watchlist** â€” Starts empty so you add only the pairs you care about. Includes sparkline trendlines, percentage change against the previous available observation, drag-to-reorder, and remove mode.
- **Theme & Preferences** â€” Light, Dark, and System theme modes, configurable default currencies, display precision (`2`, `3`, `4`, or `6` decimal places while keeping full internal precision), and one-tap **Clear saved data**.
- **Offline-First Caching** â€” Continues working offline using the latest saved Drift SQLite rates, always distinguishing cached reference dates from fresh fetches.
- **Smart Navigation & Splash** â€” Clean 2-second Ratelio splash screen and Android back-button handling that returns to **Convert** from any other tab.

---

## Architecture

Ratelio follows a local-first layered flow — keeping UI responsive with cached rates while refreshing in the background:

```mermaid
flowchart TD
    UI["Presentation Layer\nConverter | Chart | Watchlist | Settings | Currency Selector"]
    State["State Management\nAppState (ChangeNotifier + Connectivity)"]
    API["Network Service\nFrankfurter API v2"]
    PDF["PDF Export\nDirect Save to Downloads"]
    DB["Local Cache\nDrift SQLite (Android & Web)"]

    UI --> State
    UI --> PDF
    State --> API
    State --> DB
    API -->|"Fresh reference rates"| DB
    DB -->|"Cached / offline fallback"| State
```

---

## Download APKs

Choose the APK that matches your Android device:

| Architecture | Size | Best For | Download |
|---|---|---|---|
| **ARM64** *(recommended)* | ~20.9 MB | Modern Android phones | [Download ARM64](https://github.com/Sabithulla-16/Ratelio/releases/latest/download/app-arm64-v8a-release.apk) |
| **ARMv7** | ~18.9 MB | Older 32-bit Android devices | [Download ARMv7](https://github.com/Sabithulla-16/Ratelio/releases/latest/download/app-armeabi-v7a-release.apk) |
| **x86_64** | ~22.3 MB | Emulators & Chromebooks | [Download x86_64](https://github.com/Sabithulla-16/Ratelio/releases/latest/download/app-x86_64-release.apk) |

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

---

## More Details

### Tech Stack
- **Framework:** Flutter 3.41 & Dart 3.11
- **State Management:** `provider` (`ChangeNotifier`)
- **Networking:** `http` + `connectivity_plus`
- **Local Database:** `drift` + `drift_flutter` (SQLite on Android/Desktop, `sqlite3.wasm` on Web)
- **Charts & PDF:** `fl_chart`, `pdf`, `printing`, `path_provider`, `web`
- **Utilities:** `intl`, `share_plus`, `url_launcher`, `google_fonts`

### Offline Behaviour & Rate Accuracy
- **Reference Rates:** Exchange rates come from the [Frankfurter API](https://frankfurter.dev) (v2). They are reference rates for informational use, not live bank, remittance, or cash-exchange quotes.
- **Historical Data:** Weekends and market holidays may not have observations â€” Ratelio plots only actual observations returned by the provider without inventing missing days.
- **Multi-Country Currencies:** Shared currencies like `XAF`, `XCD`, `XOF`, `XDR`, and deprecated `ANG` display a clean globe icon rather than a broken flag emoji; `XPF` and `XCG` display representative territory flags (`ðŸ‡µðŸ‡«`, `ðŸ‡¨ðŸ‡¼`).
- **Separate Timestamps:** Every saved rate stores its **publication date** separately from the **fetch timestamp** and **cache status** (`Updated`, `Cached`, `Offline`), so saved rates are never presented as live.

### Privacy & Local Data
- **Zero tracking, zero accounts, zero cloud sync.**
- Your currency catalog, cached rates, watchlist, favorite currencies, recent pairs, and settings are stored strictly on your device.
- Use **Settings â†’ Clear saved data** at any time to permanently wipe all locally stored data and restore defaults.

### Troubleshooting
- **Gradle download timeout on Windows IPv6 networks:** Prefix Android builds with:
  ```powershell
  $env:JAVA_TOOL_OPTIONS = "-Djava.net.preferIPv4Stack=true"
  flutter build apk --release --split-per-abi
  ```
- **First-run empty lists:** Watchlist, Favorites, and Recent conversions intentionally start empty so you customize them to your own needs.
- **Android sideloading:** Release APKs built locally use debug signing by default for easy device testing. For Google Play publishing, configure a release upload keystore in `android/app/build.gradle.kts`.

---

## Developer

[@Sabithulla-16](https://github.com/Sabithulla-16)

---

<p align="center">
  Made with Flutter â€¢ Data powered by <a href="https://frankfurter.dev">Frankfurter API</a>
</p>
