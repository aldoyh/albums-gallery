#!/usr/bin/env bash
set -euo pipefail
yt-dlp --flat-playlist --dump-single-json "https://www.youtube.com/@Radio-Bahrain/playlists" \
  | jq -r '[.entries[] | (.thumbnails | last | .url)] | map(select(. != null))' \
  > radio_bahrain_thumbs.json
