#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"
source ./config.env

if [ ! -f "$INPUT_APK" ]; then
  echo "[ERROR] Input APK not found: $INPUT_APK" >&2
  echo "Run scripts/00_download_sample_apk.sh first, or put your own APK at this path and edit config.env." >&2
  exit 1
fi

rm -rf "$WORK_DIR"
apktool d -f "$INPUT_APK" -o "$WORK_DIR"
echo "[OK] APK decoded to $WORK_DIR"
