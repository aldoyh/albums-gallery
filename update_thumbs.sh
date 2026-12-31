#!/usr/bin/env bash
set -euo pipefail

CHANNEL_URL="https://www.youtube.com/@Radio-Bahrain/playlists"
OUTPUT_URLS="radio_bahrain_thumbs.json"
OUTPUT_MANIFEST="radio_bahrain_thumbs_manifest.json"
THUMBS_DIR="thumbs"

for cmd in yt-dlp jq curl; do
  if ! command -v "${cmd}" >/dev/null 2>&1; then
    echo "Missing required command: ${cmd}" >&2
    exit 1
  fi
done

tmp_json="$(mktemp)"
trap 'rm -f "${tmp_json}"' EXIT

echo "Fetching Radio Bahrain metadata..."
yt-dlp --flat-playlist --dump-single-json "${CHANNEL_URL}" > "${tmp_json}"

total="$(jq '.entries | length' "${tmp_json}")"
if [ "${total}" -eq 0 ]; then
  echo "No entries found for ${CHANNEL_URL}" >&2
  exit 1
fi

mkdir -p "${THUMBS_DIR}"

jq '[.entries[]
  | {
      title: (.title // "Untitled"),
      timestamp: (.timestamp // null),
      id: (.id // null),
      ieKey: (.ie_key // null),
      entryUrl: (.url // null),
      year: (
        if .timestamp != null then
          (.timestamp | strftime("%Y") | tonumber)
        else
          (if (.title // "" | test("(?:(?:19|20)[0-9]{2})")) then
            ((.title // "") | capture("(?<year>(?:19|20)[0-9]{2})").year | tonumber)
          else
            null
          end)
        end
      ),
      url: ((.thumbnails // []) | last | .url)
    }
  | select(.url != null)
]' "${tmp_json}" > "${OUTPUT_MANIFEST}"

jq -r '[.[] | .url]' "${OUTPUT_MANIFEST}" > "${OUTPUT_URLS}"

mapfile -t thumb_urls < <(jq -r '.[].url' "${OUTPUT_MANIFEST}")

download_total="${#thumb_urls[@]}"
if [ "${download_total}" -eq 0 ]; then
  echo "No thumbnail URLs extracted." >&2
  exit 1
fi

bar_width=30
start_time="$(date +%s)"
failures=0

printf 'Downloading thumbnails: [%-*s] %3d%% (%d/%d) ETA --:--\r' "${bar_width}" "" 0 0 "${download_total}"

for i in "${!thumb_urls[@]}"; do
  out_file="${THUMBS_DIR}/${i}.jpg"
  if ! curl --fail --location --silent --show-error "${thumb_urls[$i]}" --output "${out_file}"; then
    failures=$((failures + 1))
    echo
    echo "Failed to download index ${i}: ${thumb_urls[$i]}" >&2
  fi

  completed=$((i + 1))
  percent=$((completed * 100 / download_total))
  filled=$((completed * bar_width / download_total))
  empty=$((bar_width - filled))
  elapsed=$(( $(date +%s) - start_time ))
  if [ "${completed}" -gt 0 ]; then
    eta=$(( (elapsed * (download_total - completed)) / completed ))
  else
    eta=0
  fi
  eta_min=$((eta / 60))
  eta_sec=$((eta % 60))

  printf 'Downloading thumbnails: ['
  printf '%*s' "${filled}" '' | tr ' ' '#'
  printf '%*s' "${empty}" '' | tr ' ' '-'
  printf '] %3d%% (%d/%d) ETA %02d:%02d\r' "${percent}" "${completed}" "${download_total}" "${eta_min}" "${eta_sec}"
done

echo

jq --arg thumbsDir "${THUMBS_DIR}" '
  to_entries
  | map({
      index: .key,
      file: ($thumbsDir + "/" + (.key|tostring) + ".jpg"),
      title: .value.title,
      year: .value.year,
      sourceThumbnailUrl: .value.url,
      showUrl: (
        if .value.ieKey == "YoutubeTab" and .value.id != null then
          ("https://www.youtube.com/playlist?list=" + .value.id)
        elif .value.ieKey == "Youtube" and .value.entryUrl != null then
          ("https://www.youtube.com/watch?v=" + .value.entryUrl)
        elif .value.entryUrl != null and (.value.entryUrl | startswith("http")) then
          .value.entryUrl
        else
          null
        end
      )
    })
' "${OUTPUT_MANIFEST}" > "${tmp_json}"
mv "${tmp_json}" "${OUTPUT_MANIFEST}"
trap - EXIT

echo "Done. Downloaded ${download_total} thumbnails with ${failures} failures."
echo "Generated:"
echo "  - ${OUTPUT_URLS}"
echo "  - ${OUTPUT_MANIFEST}"
