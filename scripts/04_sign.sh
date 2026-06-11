#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"
source ./config.env

mkdir -p "$(dirname "$KEYSTORE")" output

if [ ! -f "$KEYSTORE" ]; then
  keytool -genkeypair \
    -v \
    -keystore "$KEYSTORE" \
    -alias "$KEY_ALIAS" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -storepass "$KEYSTORE_PASS" \
    -keypass "$KEY_PASS" \
    -dname "CN=APKTool Demo, OU=Course, O=Demo, L=Dalian, ST=Liaoning, C=CN"
  echo "[OK] Debug keystore generated: $KEYSTORE"
fi

if command -v zipalign >/dev/null 2>&1; then
  rm -f "$ALIGNED_APK"
  zipalign -p -f 4 "$UNSIGNED_APK" "$ALIGNED_APK"
else
  echo "[WARN] zipalign not found. Copying unsigned APK to aligned path."
  cp "$UNSIGNED_APK" "$ALIGNED_APK"
fi

if command -v apksigner >/dev/null 2>&1; then
  rm -f "$SIGNED_APK"
  apksigner sign \
    --ks "$KEYSTORE" \
    --ks-key-alias "$KEY_ALIAS" \
    --ks-pass "pass:$KEYSTORE_PASS" \
    --key-pass "pass:$KEY_PASS" \
    --out "$SIGNED_APK" \
    "$ALIGNED_APK"
  apksigner verify --verbose "$SIGNED_APK"
else
  echo "[WARN] apksigner not found. Falling back to jarsigner."
  cp "$ALIGNED_APK" "$SIGNED_APK"
  jarsigner -keystore "$KEYSTORE" -storepass "$KEYSTORE_PASS" -keypass "$KEY_PASS" "$SIGNED_APK" "$KEY_ALIAS"
fi

echo "[OK] Signed APK generated: $SIGNED_APK"
