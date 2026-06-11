#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"
source ./config.env

mkdir -p output
apktool b "$WORK_DIR" -o "$UNSIGNED_APK"
echo "[OK] Rebuilt unsigned APK: $UNSIGNED_APK"
