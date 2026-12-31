#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="${ROOT_DIR}/dist"
PORT="${PORT:-8080}"
REFRESH_THUMBNAILS=0
OPEN_BROWSER=1
BUILD_ONLY=0

usage() {
  cat <<'EOF'
Usage: ./build-and-run.sh [options]

Build the static gallery, start a local server, and open it in the browser.

Options:
  --port PORT       Local server port (default: 8080)
  --refresh         Refresh YouTube thumbnails before building
  --build-only      Build the deployable bundle and exit
  --no-open         Start the server without opening a browser
  -h, --help        Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --port)
      PORT="${2:-}"
      if [[ -z "${PORT}" ]]; then
        echo "Missing value for --port" >&2
        exit 1
      fi
      shift 2
      ;;
    --refresh)
      REFRESH_THUMBNAILS=1
      shift
      ;;
    --build-only)
      BUILD_ONLY=1
      shift
      ;;
    --no-open)
      OPEN_BROWSER=0
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

cd "${ROOT_DIR}"

for cmd in python3 curl; do
  if ! command -v "${cmd}" >/dev/null 2>&1; then
    echo "Missing required command: ${cmd}" >&2
    exit 1
  fi
done

if [[ "${REFRESH_THUMBNAILS}" -eq 1 ]]; then
  ./update_thumbs.sh
fi

python3 - <<'PY'
import json
import shutil
from pathlib import Path

root = Path.cwd()
dist = root / "dist"

gallery_file = root / "3D_Podcasts_Gallery.html"
manifest_file = root / "radio_bahrain_thumbs_manifest.json"
asset_files = [
    root / "radio-bh-logo-round-corners.png",
    manifest_file,
    root / "social-preview.png",
    root / "favicon.ico",
    root / "favicon-512.png",
    root / "apple-touch-icon.png",
]
required_files = [gallery_file, *asset_files]
missing = [str(path.relative_to(root)) for path in required_files if not path.is_file()]
if missing:
    raise SystemExit("Missing required gallery files:\n  " + "\n  ".join(missing))

try:
    manifest = json.loads(manifest_file.read_text(encoding="utf-8"))
except json.JSONDecodeError as error:
    raise SystemExit(f"Invalid thumbnail manifest: {error}")

if not isinstance(manifest, list) or not manifest:
    raise SystemExit("Thumbnail manifest must contain a non-empty JSON array")

thumbs_dir = root / "thumbs"
missing_thumbs = [
    item["file"]
    for item in manifest
    if isinstance(item, dict)
    and isinstance(item.get("file"), str)
    and not (root / item["file"]).is_file()
]
if missing_thumbs:
    raise SystemExit("Missing thumbnail files:\n  " + "\n  ".join(missing_thumbs[:10]))

if dist.exists():
    shutil.rmtree(dist)
dist.mkdir()

shutil.copy2(gallery_file, dist)
shutil.copy2(gallery_file, dist / "index.html")
for asset_file in asset_files:
    shutil.copy2(asset_file, dist)
if (root / "radio_bahrain_thumbs.json").is_file():
    shutil.copy2(root / "radio_bahrain_thumbs.json", dist)
shutil.copytree(thumbs_dir, dist / "thumbs")

print(f"Built gallery bundle: {dist}")
print(f"Validated {len(manifest)} manifest entries")
PY

if [[ "${BUILD_ONLY}" -eq 1 ]]; then
  exit 0
fi

echo "Starting gallery at http://127.0.0.1:${PORT}/3D_Podcasts_Gallery.html"

python3 -m http.server "${PORT}" --bind 127.0.0.1 --directory "${DIST_DIR}" &
SERVER_PID=$!

cleanup() {
  kill "${SERVER_PID}" 2>/dev/null || true
  wait "${SERVER_PID}" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

for _ in {1..30}; do
  if curl --fail --silent --show-error "http://127.0.0.1:${PORT}/3D_Podcasts_Gallery.html" >/dev/null; then
    break
  fi
  sleep 0.1
done

if ! kill -0 "${SERVER_PID}" 2>/dev/null; then
  echo "The local server stopped unexpectedly." >&2
  exit 1
fi

if [[ "${OPEN_BROWSER}" -eq 1 ]]; then
  if command -v open >/dev/null 2>&1; then
    open "http://127.0.0.1:${PORT}/3D_Podcasts_Gallery.html"
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "http://127.0.0.1:${PORT}/3D_Podcasts_Gallery.html" >/dev/null 2>&1 &
  fi
fi

echo "Server is running. Press Ctrl+C to stop."
wait "${SERVER_PID}"
