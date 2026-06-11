#!/usr/bin/env bash
set -euo pipefail

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "[ERROR] Missing command: $1" >&2
    exit 1
  fi
}

need_cmd apktool
need_cmd java
need_cmd keytool
need_cmd adb

if command -v zipalign >/dev/null 2>&1; then
  echo "[OK] zipalign found"
else
  echo "[WARN] zipalign not found. Install Android build-tools or add it to PATH."
fi

if command -v apksigner >/dev/null 2>&1; then
  echo "[OK] apksigner found"
else
  echo "[WARN] apksigner not found. Install Android build-tools or add it to PATH."
fi

echo "[OK] Basic environment check passed."
