#!/usr/bin/env bash
# Build cashvelo.apk from web app in repo root (no Gradle).
# Needs: JDK 17 (JAVA_HOME or java on PATH) + Android SDK with
# platforms;android-34 and build-tools;34.0.0 (ANDROID_HOME / ANDROID_SDK_ROOT).
# Optional env: VERSION_CODE, VERSION_NAME, OUT (output apk path).
set -euo pipefail

ANDROID_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$ANDROID_DIR/.." && pwd)"
BUILD_DIR="$ANDROID_DIR/build"
OUT="${OUT:-$ROOT_DIR/cashvelo.apk}"
VERSION_CODE="${VERSION_CODE:-1}"
VERSION_NAME="${VERSION_NAME:-1.0}"

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if [ -z "$SDK" ]; then
  for d in "$HOME/Android/Sdk" "$HOME/Library/Android/sdk" /usr/local/lib/android/sdk; do
    [ -d "$d" ] && SDK="$d" && break
  done
fi
[ -n "$SDK" ] && [ -d "$SDK" ] || { echo "Android SDK not found (set ANDROID_HOME)"; exit 1; }

BT="$(ls -d "$SDK"/build-tools/*/ 2>/dev/null | sort -V | tail -1)"
BT="${BT%/}"
[ -n "$BT" ] || { echo "No build-tools in $SDK"; exit 1; }
ANDROID_JAR="$SDK/platforms/android-34/android.jar"
[ -f "$ANDROID_JAR" ] || ANDROID_JAR="$(ls "$SDK"/platforms/*/android.jar 2>/dev/null | sort -V | tail -1)"
[ -f "$ANDROID_JAR" ] || { echo "No android.jar (install platforms;android-34)"; exit 1; }

if [ -n "${JAVA_HOME:-}" ]; then
  JAVAC="$JAVA_HOME/bin/javac"; KEYTOOL="$JAVA_HOME/bin/keytool"
  export PATH="$JAVA_HOME/bin:$PATH"  # d8/apksigner scripts call plain `java`
else
  JAVAC=javac; KEYTOOL=keytool
fi

echo "SDK=$SDK build-tools=$BT jar=$ANDROID_JAR version=$VERSION_NAME ($VERSION_CODE)"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR/gen" "$BUILD_DIR/classes" "$BUILD_DIR/dex" "$BUILD_DIR/assets"

# Web app -> APK assets (always fresh from repo root)
cp "$ROOT_DIR/index.html" "$BUILD_DIR/assets/index.html"
if [ -f "$ROOT_DIR/styles-normal.css" ]; then
  cp "$ROOT_DIR/styles-normal.css" "$BUILD_DIR/assets/styles.css"
else
  cp "$ROOT_DIR/styles.css" "$BUILD_DIR/assets/styles.css"
fi
cp "$ROOT_DIR/app.js" "$BUILD_DIR/assets/app.js"
if [ -f "$ROOT_DIR/config.js" ]; then
  cp "$ROOT_DIR/config.js" "$BUILD_DIR/assets/config.js"
else
  echo 'window.POCKETFLOW_CONFIG=window.POCKETFLOW_CONFIG||{};' > "$BUILD_DIR/assets/config.js"
fi
cp "$ANDROID_DIR/icon.svg" "$BUILD_DIR/assets/icon.svg"
# Normalise asset refs + put flat logo in header brand mark
python3 - "$BUILD_DIR/assets/index.html" <<'PYEOF'
import re,sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
s=re.sub(r'styles\.css\?[^"\']*','styles.css',s)
s=re.sub(r'app\.js\?[^"\']*','app.js',s)
logo='<span class="brand-mark" style="background:none;box-shadow:none"><img src="icon.svg" alt="CashVelo logo" style="width:100%;height:100%;border-radius:12px;display:block"></span>'
s,n=re.subn(r'<span class="brand-mark">.*?</span>',logo,s,count=1)
open(p,'w',encoding='utf-8').write(s)
print('logo in header:',bool(n))
PYEOF

# Versioned manifest copy (source stays untouched)
sed -e "s/android:versionCode=\"[^\"]*\"/android:versionCode=\"$VERSION_CODE\"/" \
    -e "s/android:versionName=\"[^\"]*\"/android:versionName=\"$VERSION_NAME\"/" \
    "$ANDROID_DIR/AndroidManifest.xml" > "$BUILD_DIR/AndroidManifest.xml"

# Resources + manifest -> unsigned apk skeleton (+ R.java)
"$BT/aapt2" compile --dir "$ANDROID_DIR/res" -o "$BUILD_DIR/res.zip"
"$BT/aapt2" link -o "$BUILD_DIR/unsigned.apk" \
  -I "$ANDROID_JAR" \
  --manifest "$BUILD_DIR/AndroidManifest.xml" \
  -A "$BUILD_DIR/assets" \
  --java "$BUILD_DIR/gen" \
  "$BUILD_DIR/res.zip"

# Java -> classes -> dex
find "$ANDROID_DIR/src" "$BUILD_DIR/gen" -name '*.java' > "$BUILD_DIR/sources.txt"
"$JAVAC" -source 8 -target 8 -bootclasspath "$ANDROID_JAR" \
  -d "$BUILD_DIR/classes" @"$BUILD_DIR/sources.txt"
"$BT/d8" --lib "$ANDROID_JAR" --output "$BUILD_DIR/dex" \
  $(find "$BUILD_DIR/classes" -name '*.class')

# Add dex, align, sign (debug key generated fresh if missing, e.g. in CI)
(cd "$BUILD_DIR/dex" && zip -q "$BUILD_DIR/unsigned.apk" classes.dex)
"$BT/zipalign" -f 4 "$BUILD_DIR/unsigned.apk" "$BUILD_DIR/aligned.apk"

KEYSTORE="$ANDROID_DIR/debug.keystore"
if [ ! -f "$KEYSTORE" ]; then
  "$KEYTOOL" -genkeypair -keystore "$KEYSTORE" -storepass android -keypass android \
    -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi
"$BT/apksigner" sign --ks "$KEYSTORE" --ks-pass pass:android --key-pass pass:android \
  --ks-key-alias androiddebugkey --out "$OUT" "$BUILD_DIR/aligned.apk"
"$BT/apksigner" verify "$OUT"
"$BT/aapt2" dump badging "$OUT" > "$BUILD_DIR/badging.txt"; sed -n "1,8p" "$BUILD_DIR/badging.txt"
echo "OK: $OUT ($(du -h "$OUT" | cut -f1))"
