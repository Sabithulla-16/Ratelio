# Ratelio — Design System (`DESIGN.md`)

Extracted from the Stitch project **Convertly Currency Converter** (`projects/5356572741519297546`, design system `Graphite & Cyan`, `assets/1a69d0deb20d4212a1f628133410cdd3`) and harmonized with `SPEC.md`.

> **Brand rename:** The app is **Ratelio** (replaces "Convertly" across all UI labels, headers, Android label, and package name `com.ratelio.app` / Dart package `ratelio`).
> **Source of truth:** Stitch screens define the visual design and layout; `SPEC.md` defines features, data behavior, navigation structure (3 bottom nav tabs: Convert, Chart, Watchlist; Settings via header icon), and terminology (never label cached/reference rates as "Live").

---

## 1. Color Palette — Graphite & Cyan

### Light Theme

| Token | Hex | Usage |
|---|---|---|
| `background` | `#F4F6F8` | Scaffold / canvas background |
| `surface` | `#FFFFFF` | Cards, inputs, bottom bar, dialogs, sheets |
| `surfaceSubtle` | `#EDF2F7` / `#F7F9FF` | Amount input inner surface, subtle recessed areas |
| `primary` | `#0891B2` | Primary Cyan — active accents, swap button, chart line, primary CTAs, selected borders |
| `primaryDeep` | `#006780` | High-contrast pressed/CTA fill matching Stitch light primary buttons |
| `primaryContainer` | `#CFFAFE` | Secondary Cyan — active nav pill, active filter chip, icon badge tint |
| `onPrimary` | `#FFFFFF` | Text & icons on primary buttons |
| `onPrimaryContainer` | `#004E61` | Text & icons on `#CFFAFE` chips / active nav pill |
| `textPrimary` | `#202B36` | Headings, currency codes, conversion amounts |
| `textSecondary` | `#718096` | Subtitles, currency names, labels, metadata |
| `border` | `#E2E8F0` | 1px card, input, chip, and divider borders |
| `positive` | `#16A34A` | Positive percentage change text & sparkline |
| `negative` | `#DC2626` | Negative percentage change, destructive actions ("Clear saved data"), error state |
| `warning` | `#B45309` | Offline / cached status notice icon tint |

### Dark Theme

| Token | Hex | Usage |
|---|---|---|
| `background` | `#101820` | Scaffold / canvas background |
| `surface` | `#1B2732` | Cards, inputs, bottom bar, dialogs, sheets |
| `surfaceSubtle` | `#15202A` | Amount input inner surface, recessed chip tracks |
| `primary` | `#22B8D1` | Primary Cyan — active accents, chart line, links |
| `primaryContainer` | `#164653` | Secondary Cyan — active nav pill, active chip, selected currency row |
| `onPrimary` | `#001F28` | High-contrast dark ink on `#22B8D1` buttons |
| `onPrimaryContainer` | `#B7EAFF` | Text & icons on `#164653` chips / active nav pill |
| `textPrimary` | `#F1F5F9` | Headings, currency codes, conversion amounts |
| `textSecondary` | `#9BAAB8` | Subtitles, currency names, labels, metadata |
| `border` | `#344452` | 1px card, input, chip, and divider borders |
| `positive` | `#34D399` | Positive percentage change text & sparkline |
| `negative` | `#FB7185` | Negative percentage change, destructive actions, error state |
| `warning` | `#FBBF24` | Offline / cached status notice icon tint |

### Stitch Material 3 Tonal Reference (from exported HTML)
The Stitch HTML uses `surface` `#F7F9FF`, `surface-container-low` `#EDF4FF`, `surface-container` `#E3EFFE`, `surface-container-highest` `#D8E4F2`, `primary` `#006780`, `secondary-container` `#BDE7EB`, `outline-variant` `#BDC8CE`, `on-surface` `#111D27`. The Flutter theme maps cleanly to the `SPEC.md` Graphite & Cyan tokens above while preserving identical visual contrast and calm tonal layering.

---

## 2. Typography — Inter

All text uses **Inter** (`google_fonts` `Inter` with bundled fallback) and enforces `FontFeature.tabularFigures()` on all numbers, rates, amounts, chart axis labels, and percentage changes.

| Role | Size | Weight | Line Height | Letter Spacing | Usage |
|---|---|---|---|---|---|
| `displayLarge` | 40px | SemiBold (600) | 48px | `-0.02em` | Converted result on Converter |
| `headlineLarge` | 28px | SemiBold (600) | 36px | `-0.015em` | Current rate on Chart, Screen titles where emphasized |
| `headlineMedium` | 22px | SemiBold (600) | 28px | `-0.01em` | Screen header titles ("Exchange Rates", "Watchlist") |
| `titleLarge` | 18px | SemiBold (600) | 24px | `0` | Brand title ("Ratelio"), section card headlines |
| `titleMedium` | 16px | Medium/SemiBold (500–600) | 22px | `0` | Currency codes (`USD`, `INR`), list row titles |
| `bodyLarge` | 16px | Regular (400) | 24px | `0` | Primary body text, input fields |
| `bodyMedium` | 14px | Regular (400) | 20px | `0` | Currency names, subtitles, helper copy |
| `labelLarge` | 14px | Medium (500) | 20px | `0` | Button labels, chip text |
| `labelMedium` | 12px | Medium (500) | 16px | `0.01em` | Uppercase section micro-labels (`AMOUNT`, `START`, `HIGH`, `LOW`), status badges |
| `labelSmall` | 11px | Medium (500) | 14px | `0.02em` | Bottom navigation labels, chart axis ticks |

---

## 3. Spacing & Radii

| Token | Value | Usage |
|---|---|---|
| `spaceXs` | 4px | Tight inline gaps (icon-to-label) |
| `spaceSm` | 8px | Chip gaps, subtle row spacing |
| `spaceMd` | 16px | Screen horizontal padding, card spacing, default card internal padding |
| `spaceLg` | 24px | Generous card padding, major section gaps |
| `spaceXl` | 32px | Large visual breaks |
| `radiusCard` | 16px | All cards, selector containers, chart container |
| `radiusButton` | 12px | Primary/secondary buttons, input fields, dropdown controls |
| `radiusPill` | 9999px | Quick-select chips, time range pills, status badges, active nav pill |
| `radiusCircle` | 9999px | Currency flag avatars (36–40px), swap button (40–44px) |

---

## 4. Elevation & Borders

- **Cards:** `1px solid border` + subtle ambient shadow in light mode (`0 2px 8px rgba(32, 43, 54, 0.04)`). Flat bordered elevation in dark mode.
- **Swap button & floating dropdowns:** `1px solid border` + `0 4px 12px rgba(32, 43, 54, 0.10)`.
- **Bottom navigation bar:** Solid `surface` fill, `1px` top `border`, height ~72px (+ safe area). Active destination uses a rounded pill (`#CFFAFE` light / `#164653` dark) wrapping the icon, matching the Stitch screens.

---

## 5. Core Components

1. **App Header:** Brand icon (`36px` rounded-circle/square badge with cyan tint), title (`Ratelio` + `Currency Converter` subtitle on Home), compact online/cached/offline status indicator, and Settings gear icon button.
2. **Currency Flag Badge:** Circular `36px`–`40px` badge displaying crisp country flag emoji (fallback to two-letter ISO region code inside a subtly tinted circle so rendering is always reliable across Android/desktop/test environments).
3. **Swap Button:** Circular `40px` button overlapping or centered between From and To currency rows, cyan fill on Home (matching Converter Light/Dark Stitch) and subtle bordered circle on Rate Chart, rotating 180° briefly on tap.
4. **Amount Input Card:** Recessed container with `AMOUNT` uppercase label, large tabular numeric `TextField` supporting decimals and large numbers, and trailing clear (`×`) button.
5. **Action Buttons:** `48px` height, `12px` radius. Primary uses solid `#0891B2` (light) / `#22B8D1` (dark) fill. Secondary uses `surface` fill with `1px border`.
6. **Trend Badge:** Compact pill showing `%` change with trend icon and green/red semantic color.
7. **Mini Sparkline (Watchlist):** Clean `CustomPainter` line chart (`64×28px`), green for positive change, red for negative, cyan for neutral.
8. **Historical Rate Chart:** Interactive `fl_chart` line chart with cyan stroke (`2.5px`), subtle vertical cyan-to-transparent gradient fill, horizontal date ticks, vertical rate ticks, dashed crosshair on touch/drag, and readout bar (`Date: ...  Rate: ...`).
9. **Time Range Selector:** Single row of 6 pill/segment buttons (`1W`, `1M`, `3M`, `1Y`, `5Y`, `MAX`). Active pill uses `primaryContainer` fill + `primary`/`onPrimaryContainer` text.
10. **Bottom Navigation Bar:** Fixed 3-tab bar: **Convert**, **Chart**, **Watchlist**. Active item highlighted with rounded pill indicator and cyan icon/label. No 4th tab.
11. **States & Dialogs:**
    - Loading: Shimmer/skeleton placeholders preserving card geometry (no full-screen spinners).
    - Offline: Banner/pill showing offline status and actual publication date; cached data stays visible.
    - Error: Compact inline card with error message and **Retry** action; cached data preserved.
    - Empty Watchlist: Centered icon badge, title *"Your watchlist is empty."*, subtitle *"Add currency pairs to track their exchange rates."*, primary button *"Add your first pair"*.
    - Empty Currency Search: Title *"No currencies found."*, subtitle *"Try another currency name or code."*.
    - Clear Saved Data Dialog: Title *"Clear saved data?"*, description per `SPEC.md`, actions *Cancel* and destructive *Clear data*.
    - Add Pair Modal/Flow: Two-step or dual-selector dialog using the shared Currency Selector to pick base & quote currencies and prevent duplicates.

---

## 6. Screen Inventory (Stitch ↔ Flutter)

| # | Screen / State | Stitch Reference (Existing) | Added Missing States |
|---|---|---|---|
| 01 | Converter (Home) | Light `9a2f56c8...`, Dark `e015f808...` | Offline & Error Banner, First-launch Loading Skeleton |
| 02 | Currency Selector | Light `852a304b...`, Dark `9c118016...` | Empty Search State |
| 03 | Rate Chart | Light `99cf33f1...`, Dark `d991b98b...` | Loading Skeleton, Error State |
| 04 | Watchlist | Light `a2166d67...`, Dark `102306b3...` | Empty State, Edit Mode, Loading Skeleton, Offline/Error |
| 05 | Settings | Light `83264760...`, Dark `4e9cd5fb...` | Clear Saved Data Confirmation Dialog |
