# Ratelio — COMPLETE UI AND FEATURE SPECIFICATION

## 1. PROJECT OVERVIEW

**Application Name:** Ratelio
**Product:** Advanced Currency Converter  
**Platform:** Android application  
**Framework:** Flutter + Dart  
**Design Identity:** Graphite & Cyan  
**Architecture:** Local-first, API-powered currency conversion  
**Backend:** None  
**Cloud Synchronization:** None  
**Authentication:** None  

Ratelio is a modern currency converter that allows users to convert currencies, explore historical exchange rates, monitor favorite currency pairs, and customize conversion preferences.

The application should be fast, lightweight, reliable, and usable offline with previously saved exchange rates.

The application has exactly:

- 4 main screens.
- 1 shared Currency Selector.
- 3 bottom navigation destinations.

---

# 2. APPLICATION NAVIGATION

## Main Navigation

Use a fixed bottom navigation bar containing:

1. Convert
2. Chart
3. Watchlist

Settings is accessible through the settings icon in the header.

### Navigation Structure

- Convert → Converter screen.
- Chart → Rate Chart screen.
- Watchlist → Watchlist screen.
- Settings icon → Settings screen.
- Currency selection → Shared Currency Selector.

The Currency Selector should open from any screen that requires currency selection.

Do not create additional navigation destinations such as History, Currency Details, or Profile.

---

# 3. SCREEN 01 — CONVERTER (HOME)

## Purpose

The primary screen where users enter an amount, select currencies, and instantly calculate the converted amount.

## A. Header

Components:
- Ratelio application icon.
- Application name: Ratelio.
- Small subtitle: Currency Converter.
- Online/offline status indicator.
- Settings icon.

## B. Amount Input

Components:
- Label: AMOUNT.
- Editable numeric input.
- Default example amount: 1,000.
- Clear input button.

Requirements:
- Support decimal values.
- Support large amounts.
- Prevent invalid numeric input.
- Handle empty input.
- Update the conversion result when the amount changes.

## C. Currency Selection

Two currency selection components.

### From Currency
- Country flag.
- Currency code.
- Currency name.
- Dropdown indicator.

Example:
🇺🇸 USD — US Dollar

### To Currency
- Country flag.
- Currency code.
- Currency name.
- Dropdown indicator.

Example:
🇮🇳 INR — Indian Rupee

### Swap Button

A circular swap button between the two currency selections.

When tapped:
- Swap the base and target currencies.
- Update the displayed exchange rate.
- Recalculate the converted amount.

## D. Conversion Result

Display the converted amount prominently.

Example:

₹90,000.00

Below:

1 USD = 90.00 INR

Actions:
- Copy result.
- Share result.

## E. Exchange Rate Information

Display:
- Last updated date.
- Exchange rate publication date.
- Data source information.
- Online/offline cache status.

Example:

Last updated: 26 Dec 2026

Using latest saved rate.

Important:
Distinguish the rate publication date from the time the application fetched the data.

Never present cached rates as live rates.

## F. Recent Currency Pairs

Section heading: Recent conversions.

Example:
- USD → INR
- EUR → USD
- GBP → INR

Requirements:
- Show recently used currency pairs.
- Tapping a pair restores it in the converter.
- Keep this section compact.

## G. View Chart

A compact navigation action:

View exchange rate chart →

Opens the Rate Chart screen with the currently selected currency pair.

## H. Bottom Navigation

- Convert — selected.
- Chart.
- Watchlist.

---

# 4. SCREEN 02 — CURRENCY SELECTOR

## Purpose

A shared currency selection interface used throughout the application.

It should open when the user taps a currency selection component.

## A. Header

Components:
- Back arrow.
- Title: Select Currency.
- Subtitle: Choose a currency to convert.

## B. Search Bar

Placeholder:

Search currency or code

Support searching by:
- Currency name.
- Currency code.
- Country name.

Include a clear search button.

## C. Favorite Currencies

Section heading: Favorites.

Show frequently used currencies:

- USD
- EUR
- GBP
- INR
- JPY

Each item should contain:
- Country flag.
- Currency code.

## D. Recently Used Currencies

Section heading: Recently used.

Display recently selected currencies.

Each row contains:
- Country flag.
- Currency name.
- Currency code.
- Selection indicator.

## E. All Currencies

A vertically scrollable list of supported currencies.

Each row contains:
- Country flag.
- Currency name.
- Three-letter currency code.
- Checkmark when selected.

Examples:
- AED — UAE Dirham.
- AUD — Australian Dollar.
- BRL — Brazilian Real.
- CAD — Canadian Dollar.
- CHF — Swiss Franc.
- CNY — Chinese Yuan.
- EUR — Euro.
- GBP — British Pound.
- INR — Indian Rupee.
- JPY — Japanese Yen.
- SGD — Singapore Dollar.
- USD — US Dollar.

The actual currency list should come from the Frankfurter currency metadata endpoint.

## F. Selection Behaviour

When a user selects a currency:
- Return to the previous screen.
- Update the selected currency.
- Refresh the conversion or chart information.
- Update recent currency selections.

## G. Empty Search State

When no matching currency exists:

Title: No currencies found.

Supporting text:
Try another currency name or code.

---

# 5. SCREEN 03 — RATE CHART

## Purpose

Allow users to understand historical exchange rate movements between two selected currencies.

This is a historical rate exploration screen, not a trading interface.

## A. Header

Components:
- Title: Exchange Rates.
- Subtitle: Track currency movements.
- Settings icon.

## B. Currency Pair Selector

Display:

🇺🇸 USD — US Dollar

Swap button.

🇮🇳 INR — Indian Rupee

Allow users to change either currency through the shared Currency Selector.

## C. Current Exchange Rate

Display:

1 USD = ₹90.00 INR

Also show:
- Latest available rate.
- Rate publication date.
- Previous available observation comparison.

## D. Performance Summary

Display:
- Current rate.
- Percentage change.
- Positive or negative movement.

Example:

Current rate: ₹90.00

Change: +1.25%

Use:
- Green for positive changes.
- Red for negative changes.

Clearly identify the comparison period.

## E. Historical Exchange Rate Chart

The main visual component.

Requirements:
- Interactive line chart.
- Cyan chart line.
- Subtle gradient fill.
- Horizontal date axis.
- Vertical exchange rate axis.
- Minimal grid lines.
- Selected point indicator.

When the user touches a chart point, show:

Date: 20 Dec 2026

Rate: ₹89.75

The chart must display actual historical observations from the provider.

Do not invent missing weekend or holiday values.

## F. Time Range Filters

Provide:

- 1W
- 1M
- 3M
- 1Y
- 5Y
- MAX

When a range is selected:
- Fetch or retrieve the corresponding historical observations.
- Update the chart.
- Update the statistics.

## G. Rate Statistics

Display three compact statistics:

START — Rate at the beginning of the selected period.

HIGH — Highest available rate during the selected period.

LOW — Lowest available rate during the selected period.

## H. Action Buttons

Primary:
Convert this pair.

Secondary:
Add to watchlist.

Convert this pair opens the Converter screen with the selected currencies.

Add to watchlist saves the pair locally.

If the pair already exists, show an appropriate saved state.

## I. Bottom Navigation

- Convert.
- Chart — selected.
- Watchlist.

---

# 6. SCREEN 04 — WATCHLIST

## Purpose

Allow users to track selected currency pairs and quickly view their exchange rate movements.

## A. Header

Components:
- Title: Watchlist.
- Subtitle: Your tracked currency pairs.
- Edit icon.
- Refresh icon.

## B. Watchlist Summary

Display:
- Number of tracked currency pairs.
- Last successful refresh time.
- Refresh status.

Example:

Your tracked pairs

3 currency pairs

Last updated: 26 Dec 2026

Avoid investment or portfolio-style statistics.

## C. Add Currency Pair

A prominent button:

+ Add currency pair

When tapped:
- Allow the user to select a base currency.
- Allow the user to select a quote currency.
- Use the shared Currency Selector.
- Save the pair locally.

Prevent duplicate pairs.

## D. Currency Pair List

Each saved pair should appear as a clean row or compact card.

### Example 1: USD → INR

- US flag.
- India flag.
- USD / INR.
- Current exchange rate.
- Percentage change.
- Small trendline.

### Example 2: EUR → USD

- EU flag.
- US flag.
- EUR / USD.
- Current exchange rate.
- Percentage change.
- Small trendline.

### Example 3: GBP → INR

- UK flag.
- India flag.
- GBP / INR.
- Current exchange rate.
- Percentage change.
- Small trendline.

Use:
- Green for positive movement.
- Red for negative movement.
- Cyan for neutral chart styling.

Percentage movement should be calculated against the previous available rate observation.

## E. Pair Interaction

When a user taps a pair:
- Navigate to the Rate Chart screen.
- Load the selected pair.
- Display its historical chart.

## F. Edit Mode

When the user taps Edit:
- Show remove controls.
- Allow reordering currency pairs.
- Provide a Done button.

Normal viewing mode should remain clean.

## G. Empty State

When the watchlist has no pairs:

Title:
Your watchlist is empty.

Supporting text:
Add currency pairs to track their exchange rates.

Button:
Add your first pair.

## H. Offline State

When offline:
- Display an offline indicator.
- Continue showing previously saved rates.
- Display the actual rate publication date.
- Do not imply that cached values are current.

## I. Loading State

- Use skeleton placeholders.
- Preserve the existing layout.
- Avoid full-screen loading spinners.

## J. Error State

- Show a compact error message.
- Provide Retry.
- Preserve previously saved information.

## K. Bottom Navigation

- Convert.
- Chart.
- Watchlist — selected.

---

# 7. SCREEN 05 — SETTINGS

## Purpose

Allow users to customize the application's appearance, default currencies, conversion precision, and locally stored data.

## A. Header

Components:
- Back arrow.
- Title: Settings.
- Subtitle: Customize your experience.

## B. Appearance

Section: Appearance.

Setting: Theme.

Options:
- Light.
- Dark.
- System.

Requirements:
- Update the application theme.
- Preserve the same component structure.
- System follows the Android device appearance.

## C. Default Currencies

Section: Default currencies.

Setting 1:
- From currency.
- Default starting currency.
- Current selection.

Setting 2:
- To currency.
- Default destination currency.
- Current selection.

Both settings open the shared Currency Selector.

## D. Conversion Preferences

Section: Conversion preferences.

Setting:
Decimal places.

Options:
- 2 decimal places.
- 3 decimal places.
- 4 decimal places.
- 6 decimal places.

This setting affects display precision only.

Stored rates and internal calculations must retain their full available precision.

## E. Local Data

Section: Local data.

Supporting text:

Your preferences, watchlist, and saved exchange rates are stored on this device.

Action:
Clear saved data.

When tapped, display a confirmation dialog.

Dialog title:
Clear saved data?

Dialog description:
This will permanently remove your saved exchange rates, watchlist, recent currencies, and preferences from this device.

Actions:
- Cancel.
- Clear data.

After confirmation, reset local data and restore sensible application defaults.

## F. About

Section: About.

Data source:
Frankfurter API.

Application version:
Version 1.0.0.

Provide a small external-link icon for the data source.

## G. Navigation

Settings is opened through the header icon.

Do not introduce a fourth bottom navigation tab.

---

# 8. DESIGN SYSTEM — GRAPHITE & CYAN

The entire application must use a consistent visual identity.

## Light Theme

| Element | Color |
|---|---|
| Background | #F4F6F8 |
| Surface | #FFFFFF |
| Primary Cyan | #0891B2 |
| Secondary Cyan | #CFFAFE |
| Primary Text | #202B36 |
| Secondary Text | #718096 |
| Border | #E2E8F0 |
| Positive | #16A34A |
| Negative | #DC2626 |

## Dark Theme

| Element | Color |
|---|---|
| Background | #101820 |
| Surface | #1B2732 |
| Primary Cyan | #22B8D1 |
| Secondary Cyan | #164653 |
| Primary Text | #F1F5F9 |
| Secondary Text | #9BAAB8 |
| Border | #344452 |
| Positive | #34D399 |
| Negative | #FB7185 |

## Typography

Use Inter.

Maintain:
- Clear heading hierarchy.
- Large readable conversion values.
- Compact secondary labels.
- Consistent font weights.

## Components

- Card radius: 16px.
- Button radius: 12px.
- Consistent icon sizes.
- Consistent currency flag sizes.
- Subtle shadows.
- Thin borders.
- Purposeful animations only.

## Visual Restrictions

Avoid:
- Excessive gradients.
- Excessive pills and chips.
- Too many cards.
- Unnecessary animations.
- Decorative financial illustrations.
- Trading terminal aesthetics.
- Portfolio dashboards.
- Extra navigation tabs.
- Unnecessary AI-generated UI elements.

Both themes must preserve identical screen layouts.

---

# 9. EXCHANGE RATE AND DATA BEHAVIOUR

## Data Provider

Use Frankfurter API v2.

Base endpoint:

https://api.frankfurter.dev/v2

Required operations:

1. Retrieve supported currencies.
2. Retrieve latest exchange rates.
3. Retrieve individual currency pair rates.
4. Retrieve historical exchange rates.
5. Retrieve historical rate ranges.

## Important Rate Rules

Frankfurter provides reference exchange rates, not guaranteed live bank, cash-exchange, or remittance rates.

Historical observations may skip weekends and holidays.

Always use the actual publication dates returned by the provider.

Never describe historical or cached rates as live rates.

## Local Storage

All data must remain on the user's device.

Android:
- SQLite using Drift.

Web, if implemented separately:
- IndexedDB using Dexie.

Store:
- Currency metadata.
- Exchange rate snapshots.
- Individual exchange rates.
- Watchlist pairs.
- Application preferences.
- Recently used currencies.

Do not introduce user accounts or cloud synchronization.

## Offline Behaviour

When the application starts:
1. Load locally stored currency metadata and rates.
2. Display cached conversion data immediately when available.
3. Check network availability.
4. Fetch updated rates when possible.
5. Preserve previously valid rates if refreshing fails.

Store three separate pieces of information:

- Rate publication date.
- Data retrieval timestamp.
- Cache status.

Cache status:
- Fresh.
- Cached.
- Offline.

If no saved rate exists, display:

Connect once to load rates.

---

# 10. COMPLETE SCREEN INVENTORY

The application must contain only these screens:

| No. | Screen | Main Purpose |
|---|---|---|
| 01 | Converter | Convert between currencies |
| 02 | Currency Selector | Select currencies throughout the app |
| 03 | Rate Chart | Explore historical exchange rates |
| 04 | Watchlist | Monitor saved currency pairs |
| 05 | Settings | Customize application preferences |

The Currency Selector is shared and is not a bottom navigation destination.

---

# 11. FINAL PRODUCT EXPERIENCE

Ratelio should provide a simple workflow:

1. Open the application.
2. Enter an amount.
3. Select the source and destination currencies.
4. Instantly view the converted result.
5. Open the chart to understand historical movements.
6. Save frequently used pairs to the watchlist.
7. Customize preferences through Settings.
8. Continue using previously saved rates when offline.

The final application should feel like a premium, lightweight fintech utility.

The primary focus is currency conversion, supported by historical charts, watchlists, and reliable local caching.

Keep the experience fast, minimal, predictable, and easy to use.