# Build LifeJourney APK for Android Phone

The Flutter app is ready in this folder. Follow these steps on your Linux PC to create an installable `.apk`.

## Quick way (recommended)

Open a terminal and run:

```bash
# 1. Install Flutter and Java (enter your password when asked)
sudo snap install flutter --classic
sudo apt update && sudo apt install -y openjdk-17-jdk

# 2. Accept Android licenses
flutter doctor --android-licenses
# Press 'y' for each prompt

# 3. Build the APK
cd /home/msp/Downloads/LifeJourneyV2/lifejourney_flutter
flutter create --org com.lifejourney .
flutter pub get
flutter build apk --release
```

## Your APK file

After a successful build:

```
/home/msp/Downloads/LifeJourneyV2/lifejourney_flutter/build/app/outputs/flutter-apk/app-release.apk
```

Copy this file to your Android phone and open it to install.

### Install on phone

1. Copy `app-release.apk` to the phone (USB, Google Drive, etc.)
2. On the phone: **Settings → Security → Install unknown apps** (allow Files or Chrome)
3. Tap the APK file and tap **Install**

## If build fails

Run diagnostics:

```bash
flutter doctor -v
```

You need:
- Flutter (channel stable)
- Android toolchain (Android SDK)
- Java JDK 17

Install Android SDK command-line tools if `flutter doctor` shows Android issues:

```bash
sudo apt install -y android-sdk
```

Or install [Android Studio](https://developer.android.com/studio) once; it includes the SDK.

## Automated build (no snap)

If you cannot use snap, run the project script (downloads ~660 MB Flutter SDK first):

```bash
bash /home/msp/Downloads/LifeJourneyV2/build_complete_apk.sh
```

Output APK:

```
/home/msp/Downloads/LifeJourneyV2/LifeJourney-release.apk
```

Check progress:

```bash
tail -f /home/msp/Downloads/LifeJourneyV2/apk_build.log
```

## App features (same as web)

- Expense Manager
- Want vs Need Shopping
- Travel Planner
- Expense Notebook
- Currency Converter (needs internet for live rates)
