# Wallos Mobile

Native Flutter Android client for self-hosted [Wallos](https://github.com/ellite/Wallos) subscription tracker.

## Features

- Connect to any self-hosted Wallos instance via Server URL + API Key (stored securely with `FlutterSecureStorage`).
- English (default) and Turkish (`EN / TR`) UI language support, persisted locally and switchable on both the connect screen and Settings.
- Light, Dark, and System theme modes plus Wallos accent color themes (`blue`, `green`, `purple`, `red`, `yellow`, `custom`).
- 5 Wallos tabs: Dashboard, Subscriptions (filter/sort/add/edit/clone/mark paid), Calendar, Statistics (`fl_chart`), and Settings.
- Wallos Logo & Icon Search (`selfh.st`, `homarr-labs/dashboard-icons`, and domain favicon lookup).
- Automatic next payment date calculation matching Wallos billing cycles.
- Automated Android APK builds via GitHub Actions.

## Quick Setup

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Run tests & analyzer:
   ```bash
   flutter analyze --fatal-infos && flutter test
   ```
3. Build release APK:
   ```bash
   flutter build apk --release
   ```
4. Enter your Wallos server URL (e.g. `https://wallos.example.com`) and your API Key from **Wallos -> Profile -> API Key**.
