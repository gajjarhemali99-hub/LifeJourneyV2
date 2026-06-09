#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TOOLS="$HOME/lifejourney_build_tools"
FLUTTER_ROOT="${FLUTTER_ROOT:-/tmp/flutter_sdk}"
export ANDROID_HOME="${ANDROID_HOME:-$TOOLS/android-sdk}"
export JAVA_HOME="${JAVA_HOME:-$TOOLS/jdk-17}"
export PATH="$FLUTTER_ROOT/bin:$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

log() { echo "[$(date +%H:%M:%S)] $*"; }

# --- JDK ---
if [ ! -x "$JAVA_HOME/bin/java" ]; then
  log "Installing JDK 17..."
  mkdir -p "$TOOLS"
  cd "$TOOLS"
  curl -fsSL -o jdk17.tar.gz \
    "https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.13%2B11/OpenJDK17U-jdk_x64_linux_hotspot_17.0.13_11.tar.gz"
  tar -xzf jdk17.tar.gz
  rm -rf jdk-17 && mv jdk-17.0.13+11 jdk-17
  rm -f jdk17.tar.gz
fi
java -version

# --- Dart SDK for Flutter ---
ZIP="$FLUTTER_ROOT/bin/cache/dart-sdk-linux-x64.zip"
TARGET=233130352
CUR=$(stat -c%s "$ZIP" 2>/dev/null || echo 0)
if [ "$CUR" -lt "$TARGET" ]; then
  log "Downloading Dart SDK ($CUR / $TARGET)..."
  curl -fL --continue-at - -o "$ZIP" \
    "https://storage.googleapis.com/flutter_infra_release/flutter/c416acfeb8126e097f758c664aaa3da929e27da0/dart-sdk-linux-x64.zip"
fi
if [ ! -x "$FLUTTER_ROOT/bin/cache/dart-sdk/bin/dart" ]; then
  log "Extracting Dart SDK..."
  bash "$FLUTTER_ROOT/bin/internal/update_dart_sdk.sh"
fi
"$FLUTTER_ROOT/bin/cache/dart-sdk/bin/dart" --version

# --- Android SDK (cmdline-tools) ---
if [ ! -d "$ANDROID_HOME/cmdline-tools/latest" ]; then
  log "Installing Android command-line tools..."
  mkdir -p "$TOOLS" "$ANDROID_HOME"
  cd "$TOOLS"
  curl -fsSL -o cmdtools.zip \
    "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
  rm -rf android-cmdline-tools
  unzip -q cmdtools.zip -d android-cmdline-tools
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  rm -rf "$ANDROID_HOME/cmdline-tools/latest"
  mv android-cmdline-tools/cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
  rm -rf android-cmdline-tools cmdtools.zip
fi

log "Installing Android SDK packages..."
yes | sdkmanager --licenses >/dev/null 2>&1 || true
sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0" "ndk;26.1.10909125"

# --- Flutter project ---
cd "$PROJECT_DIR"
if [ ! -d android ]; then
  log "Creating Flutter platform folders..."
  flutter create --org com.lifejourney .
fi

# Internet permission for currency API
MANIFEST="$PROJECT_DIR/android/app/src/main/AndroidManifest.xml"
if ! grep -q "INTERNET" "$MANIFEST" 2>/dev/null; then
  sed -i 's/<manifest/<manifest xmlns:android="http:\/\/schemas.android.com\/apk\/res\/android"\n    /' "$MANIFEST" 2>/dev/null || true
  sed -i 's/<application/    <uses-permission android:name="android.permission.INTERNET"\/>\n    <application/' "$MANIFEST" || \
  perl -i -0pe 's/(<manifest[^>]*>)/$1\n    <uses-permission android:name="android.permission.INTERNET"\/>/s' "$MANIFEST"
fi

log "Flutter pub get..."
flutter pub get

log "Building release APK..."
flutter build apk --release

APK="$PROJECT_DIR/build/app/outputs/flutter-apk/app-release.apk"
OUT="$PROJECT_DIR/../LifeJourney-release.apk"
cp "$APK" "$OUT"
log "DONE: $OUT"
ls -lh "$OUT"
