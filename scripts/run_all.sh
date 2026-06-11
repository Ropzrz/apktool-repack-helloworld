#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

if [ ! -f config.env ]; then
  cp config.example.env config.env
  echo "[INFO] Created config.env from template."
fi

source ./config.env
if [ ! -f "$INPUT_APK" ]; then
  bash scripts/00_download_sample_apk.sh
fi

bash scripts/00_check_env.sh
bash scripts/01_decode.sh
bash scripts/02_patch.sh
bash scripts/03_build.sh
bash scripts/04_sign.sh

echo "[DONE] Full APKTool workflow completed. Signed APK is in output/."
