#!/bin/bash
set -euo pipefail
LOG="$HOME/Downloads/LifeJourneyV2/apk_build.log"
exec > >(tee -a "$LOG") 2>&1

TOOLS="$HOME/lifejourney_build_tools"
FLUTTER_ROOT=/tmp/flutter_sdk
PROJECT="$HOME/Downloads/LifeJourneyV2/lifejourney_flutter"
export JAVA_HOME="$TOOLS/jdk-17"
export ANDROID_HOME="$TOOLS/android-sdk"
export PATH="$FLUTTER_ROOT/bin:$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

log() { echo "[$(date +%H:%M:%S)] $*"; }

# Wait for / ensure Dart SDK
ZIP="$FLUTTER_ROOT/bin/cache/dart-sdk-linux-x64.zip"
if [ ! -x "$FLUTTER_ROOT/bin/cache/dart-sdk/bin/dart" ]; then
  if [ ! -f "$ZIP" ] || [ "$(stat -c%s "$ZIP" 2>/dev/null || echo 0)" -lt 233130352 ]; then
    log "Downloading Dart SDK..."
    rm -f "$ZIP"
    curl -fL --retry 10 -o "$ZIP" \
      "https://storage.googleapis.com/flutter_infra_release/flutter/c416acfeb8126e097f758c664aaa3da929e27da0/dart-sdk-linux-x64.zip"
  fi
  bash "$FLUTTER_ROOT/bin/internal/update_dart_sdk.sh"
fi
flutter --version

# Android SDK
if [ ! -d "$ANDROID_HOME/cmdline-tools/latest" ]; then
  log "Installing Android SDK..."
  mkdir -p "$TOOLS" "$ANDROID_HOME"
  cd "$TOOLS"
  curl -fL -o cmdtools.zip \
    "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
  unzip -qo cmdtools.zip -d android-cmdline-tools
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  rm -rf "$ANDROID_HOME/cmdline-tools/latest"
  mv android-cmdline-tools/cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
  rm -rf android-cmdline-tools cmdtools.zip
fi
yes | sdkmanager --licenses >/dev/null 2>&1 || true
sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"

cd "$PROJECT"
if [ ! -d android ]; then
  log "flutter create..."
  flutter create --org com.lifejourney .
fi

MANIFEST="$PROJECT/android/app/src/main/AndroidManifest.xml"
if [ -f "$MANIFEST" ] && ! grep -q INTERNET "$MANIFEST"; then
  sed -i '/<application/i\    <uses-permission android:name="android.permission.INTERNET"/>' "$MANIFEST"
fi

flutter pub get
log "Building APK..."
flutter build apk --release

OUT="$HOME/Downloads/LifeJourneyV2/LifeJourney-release.apk"
cp build/app/outputs/flutter-apk/app-release.apk "$OUT"
log "APK READY: $OUT"
ls -lh "$OUT"
