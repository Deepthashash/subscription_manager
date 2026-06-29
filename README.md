# Subscription Manager

An Android-only Flutter prototype that tracks subscriptions and recurring expenses by:
- Manually adding subscriptions
- Scanning bank SMS messages to auto-detect recurring transactions

Built as a prototype that can be extended into a commercial B2C app later.

## Features (MVP)

- **Dashboard** — monthly / yearly spend, active count, upcoming renewals, budget progress.
- **Manual subscription entry** — name, amount, currency, billing cycle, category, payment method.
- **SMS scan** — reads inbox messages, parses amount/merchant, suggests recurring subscriptions.
- **Renewal alerts** — local notification 24 hours before renewal.
- **Budget alerts** — set a monthly budget; get notified when subscription spend exceeds it.
- **Category breakdown** — pie chart of spending by category.
- **Subscription details** — edit, pause/resume, delete.

## Architecture

```
lib/
  main.dart                        // App entry point
  models/                          // Subscription, SmsTransaction
  services/                        // Database, SMS, Notifications
  providers/                       // AppProvider (state management)
  screens/                         // UI screens
  widgets/                         // Reusable UI widgets
```

## Tech Stack

- Flutter 3.22.2
- Dart 3.4.3
- Provider (state management)
- sqflite (local database)
- telephony (SMS read + background listener)
- flutter_local_notifications (renewal alerts)
- fl_chart (category chart)

## Run on Android

```bash
# 1. Ensure Flutter, Android SDK, and Java 17 are on PATH
export JAVA_HOME=/home/deeptha/devtools/jdk/java-17
export PATH="/home/deeptha/devtools/jdk/java-17/bin:\
/home/deeptha/devtools/android-sdk/cmdline-tools/latest/bin:\
/home/deeptha/devtools/android-sdk/platform-tools:\
/home/deeptha/devtools/flutter/bin:\
$PATH"

# 2. Install dependencies
cd /home/deeptha/IdeaProjects/subscription_manager
flutter pub get

# 3. Run on a connected Android device
flutter run

# 4. Or build a debug APK
flutter build apk --debug
```

## Important Notes

- **Android only** — iOS cannot read SMS automatically.
- SMS parsing uses regex heuristics. Bank formats vary, so the parser will need refinement for your local banks.
- `telephony` is discontinued; for production, consider migrating to `flutter_sms_inbox` or a native SMS plugin.
- Minimum Android SDK: 23 (Android 6.0).

## Next Steps for Commercial Version

1. Add cloud sync / backup.
2. Add cancellation assistant (web links or deep links).
3. Add price-change detection and renewal reminders.
4. Add multi-currency and regional bank templates.
5. Replace SMS-only with optional open-banking APIs where available.
