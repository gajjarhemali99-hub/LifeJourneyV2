#!/bin/bash
set -euo pipefail
LOG="$HOME/Downloads/LifeJourneyV2/apk_build.log"
exec > >(tee "$LOG") 2>&1

TOOLS="$HOME/lifejourney_build_tools"
FLUTTER_DIR="$TOOLS/flutter"
PROJECT="$HOME/Downloads/LifeJourneyV2/lifejourney_flutter"
export JAVA_HOME="$TOOLS/jdk-17"
export ANDROID_HOME="$TOOLS/android-sdk"
export PATH="$FLUTTER_DIR/bin:$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

log() { echo "[$(date +%H:%M:%S)] $*"; }

log "=== LifeJourney APK Build ==="
java -version 2>&1 | head -1

# Use system Flutter if available (snap/apt) — skips 660MB download
if command -v flutter >/dev/null 2>&1 && flutter --version >/dev/null 2>&1; then
  FLUTTER_DIR="$(dirname "$(dirname "$(command -v flutter)")")"
  export PATH="$(dirname "$(command -v flutter)"):$PATH"
  log "Using system Flutter: $(command -v flutter)"
elif [ -x "$FLUTTER_DIR/bin/flutter" ]; then
  export PATH="$FLUTTER_DIR/bin:$PATH"
  log "Using cached Flutter at $FLUTTER_DIR"
fi

# Full Flutter SDK bundle (includes Dart)
if ! command -v flutter >/dev/null 2>&1 && [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  TAR="$TOOLS/flutter_linux.tar.xz"
  if [ ! -f "$TAR" ]; then
    log "Downloading Flutter SDK (~660 MB)..."
    curl -fL --retry 10 -o "$TAR" \
      "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.24.5-stable.tar.xz"
  fi
  log "Extracting Flutter..."
  rm -rf "$FLUTTER_DIR"
  tar -xf "$TAR" -C "$TOOLS"
  mv "$TOOLS/flutter" "$FLUTTER_DIR"
fi
flutter --version

# Android SDK
if [ ! -d "$ANDROID_HOME/cmdline-tools/latest" ]; then
  log "Installing Android SDK..."
  mkdir -p "$ANDROID_HOME"
  cd "$TOOLS"
  curl -fL -o cmdtools.zip \
    "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
  unzip -qo cmdtools.zip -d android-cmdline-tools
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  mv android-cmdline-tools/cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
  rm -rf android-cmdline-tools cmdtools.zip
fi
yes | sdkmanager --licenses >/dev/null 2>&1 || true
sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"

cd "$PROJECT"
if [ ! -d android ]; then
  log "Creating Android project..."
  flutter create --org com.lifejourney .
fi
MANIFEST="$PROJECT/android/app/src/main/AndroidManifest.xml"
grep -q INTERNET "$MANIFEST" 2>/dev/null || \
  sed -i '/<application/i\    <uses-permission android:name="android.permission.INTERNET"/>' "$MANIFEST"

flutter pub get
log "Building release APK (this may take several minutes)..."
flutter build apk --release

OUT="$HOME/Downloads/LifeJourneyV2/LifeJourney-release.apk"
cp build/app/outputs/flutter-apk/app-release.apk "$OUT"
log "SUCCESS! APK: $OUT"
ls -lh "$OUT"
