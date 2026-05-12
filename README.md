# AuraScan

AuraScan is a Flutter-based personal progression app that blends habit tracking, lightweight health signals, and RPG-style rewards.

It helps users stay consistent by turning daily actions into quests, rituals, XP, streaks, and an evolving Aura Force score.

## What the App Does

- Lets users create an account and keep data separated per user (local-only authentication).
- Tracks quest completion with difficulty-based XP rewards.
- Tracks repeatable daily rituals with streak and consistency metrics.
- Logs user activity over time so progression is visible and persistent.
- Computes an Aura Force score based on behavior + health inputs.
- Syncs steps (Health Connect) and screen time (Usage Stats permission) on Android.
- Sends instant and scheduled notifications for rank-ups, reminders, and streak protection.

## Core Gameplay System

- Quests:
  - Difficulty levels: Easy, Normal, Hard, Legendary.
  - XP accumulates toward levels.
  - Level formula: every 500 XP increases level by 1.
- Rituals:
  - Daily completion status resets each day.
  - Tracks current streak, longest streak, weekly consistency, and monthly consistency.
- Aura Force (AF):
  - Score range: 1-100.
  - Uses BMI, walking steps, screen time, quest completion, ritual consistency, and streak context.
  - Includes a calibration phase that increases confidence over roughly 30 days.

## Tech Stack

- Flutter + Dart
- State management: provider
- Local persistence: hive + hive_flutter
- Charts and visual effects: fl_chart, percent_indicator, flutter_animate, lottie, confetti
- Identity and security: local user model + SHA-256 password hashing
- Device integrations:
  - health (Health Connect / steps)
  - platform channel for Android screen-time usage stats
  - flutter_local_notifications + timezone

## Project Structure

```text
lib/
  main.dart                    App bootstrap, Hive setup, providers, app shell
  models/                      Data models (Quest, Ritual, Vitality, Log, User)
  providers/                   Business logic and state for features
  screens/                     UI screens (home, quests, rituals, vitality, auth, profile)
  services/                    Health, notifications, migrations, screen-time bridge
  theme/                       App color + theme configuration
  widgets/                     Reusable custom widgets and bottom sheets
android/
  app/src/main/                Android manifest, permissions, native integration
assets/
  images/                      App assets
```

## Requirements

- Flutter SDK (stable)
- Dart SDK (bundled with Flutter)
- Android Studio (for Android SDK, emulator, platform tools)
- Android device/emulator running API level 26+

## Setup

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Verify toolchain

```bash
flutter doctor
```

If licenses are pending:

```bash
flutter doctor --android-licenses
```

### 3. Run the app

```bash
flutter run
```

## Build Release APK

```bash
flutter build apk --release
```

APK output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Android Permissions Used

AuraScan requests Android permissions for:

- Notifications (`POST_NOTIFICATIONS`)
- Boot handling for scheduled reminders (`RECEIVE_BOOT_COMPLETED`)
- Vibration (`VIBRATE`)
- Exact alarms (`SCHEDULE_EXACT_ALARM`)
- Health steps read/write (`android.permission.health.READ_STEPS`, `WRITE_STEPS`)
- Usage stats for screen-time estimation (`PACKAGE_USAGE_STATS`)

Note: some of these require explicit user approval through Android settings screens.

## Data & Privacy

- Primary storage is local on-device using Hive boxes.
- Accounts are local to device storage; no backend API is configured in this project.
- Passwords are stored as SHA-256 hashes (not plain text).

## Troubleshooting

- `flutter` not recognized:
  - Ensure Flutter `bin` is added to your PATH and reopen terminal.
- Package resolution issues:
  - Run `flutter clean` and then `flutter pub get`.
- Health step sync not working:
  - Install/enable Health Connect and grant required permissions.
- Screen-time sync not working:
  - Grant Usage Access in Android settings when prompted.
- Notification reminders not firing:
  - Ensure notification permission is granted and battery restrictions are relaxed.

## Current Scope

This repository currently targets Android-first behavior for health and screen-time integrations. iOS support exists in Flutter dependencies but parity for all integrations is not yet implemented in this codebase.