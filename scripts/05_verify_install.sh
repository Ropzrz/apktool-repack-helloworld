#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"
source ./config.env

if ! adb get-state >/dev/null 2>&1; then
  echo "[ERROR] No adb device/emulator found. Start an emulator or connect a phone with USB debugging enabled." >&2
  exit 1
fi

adb install -r "$SIGNED_APK"
echo "[OK] APK installed."
echo "[INFO] Checking package list for probable app package..."
adb shell pm list packages | grep -i "helloworldselfaware\|appliberated\|helloworld" || true

echo "[INFO] Start the app manually, then run this to capture log marker:"
echo "       adb logcat -d | grep APKTOOL_REPACK_DEMO"
