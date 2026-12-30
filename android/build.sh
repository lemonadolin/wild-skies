#!/usr/bin/env bash
# Build the Wild Skies Android APK without Gradle.
# Needs: JDK 17+, Android SDK platform android-34, build-tools 34.0.0, zip.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ANDROID_DIR="$ROOT/android"
BUILD_DIR="$ANDROID_DIR/build"
DIST_DIR="$ROOT/dist"

if [ -z "${ANDROID_HOME:-}" ]; then
  echo "Set ANDROID_HOME to your Android SDK folder first." >&2
  exit 1
fi

if [ -n "${JAVA_HOME:-}" ]; then
  export PATH="$JAVA_HOME/bin:$PATH"
fi

BUILD_TOOLS="${BUILD_TOOLS:-$ANDROID_HOME/build-tools/34.0.0}"
PLATFORM_JAR="$ANDROID_HOME/platforms/android-34/android.jar"
AAPT2="$BUILD_TOOLS/aapt2"
D8="$BUILD_TOOLS/d8"
ZIPALIGN="$BUILD_TOOLS/zipalign"
APKSIGNER="$BUILD_TOOLS/apksigner"
KEYTOOL="${JAVA_HOME:+$JAVA_HOME/bin/}keytool"
JAVAC="${JAVA_HOME:+$JAVA_HOME/bin/}javac"

for tool in "$PLATFORM_JAR" "$AAPT2" "$D8" "$ZIPALIGN" "$APKSIGNER"; do
  if [ ! -e "$tool" ]; then
    echo "Missing Android build tool: $tool" >&2
    exit 1
  fi
done

echo "1/6 Copy game files into the app"
rm -rf "$BUILD_DIR"
mkdir -p "$ANDROID_DIR/assets/www" "$DIST_DIR"
cp "$ROOT/index.html" "$ROOT/styles.css" "$ROOT/game.js" "$ANDROID_DIR/assets/www/"

echo "2/6 Compile resources and package assets"
mkdir -p "$BUILD_DIR/gen" "$BUILD_DIR/classes" "$BUILD_DIR/dex"
"$AAPT2" compile --dir "$ANDROID_DIR/res" -o "$BUILD_DIR/res.zip"
"$AAPT2" link \
  -o "$BUILD_DIR/base.apk" \
  -I "$PLATFORM_JAR" \
  --manifest "$ANDROID_DIR/AndroidManifest.xml" \
  -A "$ANDROID_DIR/assets" \
  --java "$BUILD_DIR/gen" \
  -R "$BUILD_DIR/res.zip" \
  --min-sdk-version 24 \
  --target-sdk-version 34 \
  --version-code 1 \
  --version-name 1.0.0 \
  --auto-add-overlay

echo "3/6 Compile Java and make classes.dex"
"$JAVAC" -source 8 -target 8 -Xlint:-options \
  -classpath "$PLATFORM_JAR" \
  -d "$BUILD_DIR/classes" \
  "$ANDROID_DIR/java/com/freebuff/wildskies/MainActivity.java"
"$D8" --release --lib "$PLATFORM_JAR" --min-api 24 \
  --output "$BUILD_DIR/dex" \
  $(find "$BUILD_DIR/classes" -name '*.class')

echo "4/6 Add dex and align the APK"
(cd "$BUILD_DIR/dex" && zip -q "$BUILD_DIR/base.apk" classes.dex)
"$ZIPALIGN" -f -p 4 "$BUILD_DIR/base.apk" "$BUILD_DIR/aligned.apk"

echo "5/6 Sign the APK"
KEYSTORE="$ANDROID_DIR/keystore/wild-skies.jks"
KEY_ALIAS="wildskies"
KEY_PASS="wildskies2026"
mkdir -p "$(dirname "$KEYSTORE")"
if [ ! -f "$KEYSTORE" ]; then
  "$KEYTOOL" -genkeypair \
    -keystore "$KEYSTORE" \
    -storetype PKCS12 \
    -alias "$KEY_ALIAS" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -storepass "$KEY_PASS" \
    -keypass "$KEY_PASS" \
    -dname "CN=Wild Skies, OU=Game, O=Wild Skies, C=US" >/dev/null
fi
"$APKSIGNER" sign \
  --ks "$KEYSTORE" \
  --ks-key-alias "$KEY_ALIAS" \
  --ks-pass "pass:$KEY_PASS" \
  --key-pass "pass:$KEY_PASS" \
  --out "$DIST_DIR/WildSkies.apk" \
  "$BUILD_DIR/aligned.apk"

echo "6/6 Verify the signature and alignment"
"$APKSIGNER" verify --verbose "$DIST_DIR/WildSkies.apk" | grep -E "Verifies|Verified using"
"$ZIPALIGN" -c 4 "$DIST_DIR/WildSkies.apk"
cp -f "$DIST_DIR/WildSkies.apk" "$ROOT/WildSkies.apk"
echo "Built: $ROOT/WildSkies.apk ($(du -h "$ROOT/WildSkies.apk" | cut -f1))"
