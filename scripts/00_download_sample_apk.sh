#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"
mkdir -p apk

OUT="apk/HelloWorldSelfAware.apk"
if [ -f "$OUT" ]; then
  echo "[OK] Sample APK already exists: $OUT"
  exit 0
fi

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "[ERROR] Missing command: $1" >&2
    exit 1
  fi
}
need_cmd curl
need_cmd python3

API_URL="https://api.github.com/repos/Appliberated/HelloWorldSelfAware/releases/latest"
TMP_JSON="apk/latest_release.json"

echo "[INFO] Fetching release metadata from GitHub..."
curl -L --fail --silent --show-error "$API_URL" -o "$TMP_JSON"

APK_URL=$(python3 - <<'PY'
import json
from pathlib import Path
data=json.loads(Path('apk/latest_release.json').read_text(encoding='utf-8'))
for asset in data.get('assets', []):
    name=asset.get('name','')
    url=asset.get('browser_download_url','')
    if name.lower().endswith('.apk') and url:
        print(url)
        break
PY
)

if [ -z "${APK_URL:-}" ]; then
  echo "[ERROR] Could not find an APK asset in the latest GitHub release." >&2
  echo "Open https://github.com/Appliberated/HelloWorldSelfAware/releases and download the .apk manually to $OUT" >&2
  exit 1
fi

echo "[INFO] Downloading APK asset: $APK_URL"
curl -L --fail --progress-bar "$APK_URL" -o "$OUT"
echo "[OK] Sample APK downloaded to: $OUT"
