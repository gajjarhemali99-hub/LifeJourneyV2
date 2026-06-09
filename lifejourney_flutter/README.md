# LifeJourney Flutter App

Mobile version of LifeJourney with the same features as the Django web app:

- **Expense Manager** – yearly calendar (2026–2046)
- **Want vs Need Shopping** – track needs and wants
- **Travel Planner** – India/Foreign destinations, notes, places, expenses, budget, packing
- **Expense Notebook** – monthly notes
- **Currency Converter** – live rates to INR (requires internet)

## Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.16+
- Android SDK for APK builds (`ANDROID_HOME` set)

## Run on device/emulator

```bash
cd lifejourney_flutter
flutter pub get
flutter run
```

## Build APK

```bash
chmod +x build_apk.sh
./build_apk.sh
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## UI

Pink/cyan gradient theme matching the original LifeJourney web design, with card-based navigation and Material 3 styling.
