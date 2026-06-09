#!/bin/bash
# Build LifeJourney release APK
# Requires: Flutter SDK, Android SDK (ANDROID_HOME)

set -e

FLUTTER="${FLUTTER:-flutter}"
if [ -x "/tmp/flutter_sdk/bin/flutter" ]; then
  FLUTTER="/tmp/flutter_sdk/bin/flutter"
  export PATH="/tmp/flutter_sdk/bin:$PATH"
fi

cd "$(dirname "$0")"

echo "==> Flutter pub get"
$FLUTTER pub get

echo "==> Building release APK..."
$FLUTTER build apk --release

APK="build/app/outputs/flutter-apk/app-release.apk"
if [ -f "$APK" ]; then
  cp "$APK" ../LifeJourney-release.apk
  echo ""
  echo "SUCCESS! APK built:"
  echo "  $(pwd)/$APK"
  echo "  $(dirname "$(pwd)")/LifeJourney-release.apk"
  ls -lh "$APK" ../LifeJourney-release.apk
else
  echo "Build finished but APK not found at $APK"
  exit 1
fi
