#!/usr/bin/env bash
set -euo pipefail

CHANNEL_URL="https://www.youtube.com/@Radio-Bahrain/playlists"
OUTPUT_URLS="radio_bahrain_thumbs.json"
OUTPUT_MANIFEST="radio_bahrain_thumbs_manifest.json"
THUMBS_DIR="thumbs"

for cmd in yt-dlp jq curl python3; do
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

echo "Enriching playlist descriptions and summaries..."
python3 - <<'PY'
import json
import re
import subprocess
import urllib.request
import urllib.parse
from pathlib import Path

manifest_path = Path("radio_bahrain_thumbs_manifest.json")
manifest = json.loads(manifest_path.read_text(encoding="utf-8"))

def compact(text, max_len=220):
    if not isinstance(text, str):
        return ""
    text = re.sub(r"\s+", " ", text).strip()
    if not text:
        return ""
    if len(text) > max_len:
        return text[: max_len - 1].rstrip() + "…"
    return text

def infer_from_title(title):
    t = (title or "").lower()
    if "بودكاست" in t or "podcast" in t:
        return "سلسلة حوارات وحلقات معرفية منوعة من إذاعة البحرين."
    if any(k in t for k in ["ليغ", "الدوري", "مونديال", "فورملا", "⚽"]):
        return "تغطية رياضية وتحليلات للمنافسات المحلية والدولية."
    if "مباشر" in t or "live" in t:
        return "برنامج مباشر بتفاعل يومي وموضوعات من نبض المجتمع."
    if any(k in t for k in ["جلسة", "فنون", "اسطوانة", "فن"]):
        return "جلسات فنية وموسيقية مختارة من مكتبة راديو البحرين."
    if "برامج خاصة" in t:
        return "مختارات خاصة ومواسم نوعية من إنتاج راديو البحرين."
    return "محتوى إذاعي متنوع يجمع بين الثقافة والترفيه والمعرفة."

def is_valid_show_url(url):
    try:
        parsed = urllib.parse.urlparse(url)
    except Exception:
        return False
    if parsed.scheme not in {"https", "http"}:
        return False
    host = parsed.netloc.lower()
    if "youtube.com" not in host and "youtu.be" not in host:
        return False
    if "/playlist" in parsed.path and "list" not in urllib.parse.parse_qs(parsed.query):
        return False
    return True

def fetch_detail(show_url):
    try:
        proc = subprocess.run(
            ["yt-dlp", "--skip-download", "--dump-single-json", "--no-warnings", show_url],
            check=True,
            capture_output=True,
            text=True,
            timeout=45,
        )
        return json.loads(proc.stdout)
    except Exception:
        return {}

def extract_episode_hint(detail):
    entries = detail.get("entries")
    if not isinstance(entries, list):
        return ""
    titles = []
    for entry in entries:
        if not isinstance(entry, dict):
            continue
        title = compact(entry.get("title"), 60)
        if title:
            titles.append(title)
        if len(titles) >= 3:
            break
    if not titles:
        return ""
    return "حلقات مثل: " + " • ".join(titles)

invalid_links = []
unreachable_links = []

for idx, item in enumerate(manifest):
    title = item.get("title", f"Artwork {idx + 1}")
    show_url = item.get("showUrl")
    summary = ""
    description = ""

    if isinstance(show_url, str) and show_url:
        if not is_valid_show_url(show_url):
            invalid_links.append((idx, title, show_url))
        else:
            try:
                req = urllib.request.Request(show_url, method="HEAD", headers={"User-Agent": "Mozilla/5.0"})
                with urllib.request.urlopen(req, timeout=15):
                    pass
            except Exception:
                unreachable_links.append((idx, title, show_url))

            detail = fetch_detail(show_url)
            description = compact(
                detail.get("description")
                or detail.get("playlist_description")
                or detail.get("channel_description")
            )
            summary = description or compact(extract_episode_hint(detail), 180)

    if not summary:
        summary = infer_from_title(title)

    item["description"] = description or None
    item["summary"] = compact(summary, 180)
    print(f"[{idx + 1:02d}/{len(manifest)}] summary ready: {title}")

manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

print(f"\nUpdated {len(manifest)} manifest entries with summary metadata.")
print(f"Invalid links: {len(invalid_links)}")
print(f"Unreachable links: {len(unreachable_links)}")
if invalid_links:
    for idx, title, url in invalid_links[:8]:
        print(f"  - invalid [{idx}] {title}: {url}")
if unreachable_links:
    for idx, title, url in unreachable_links[:8]:
        print(f"  - unreachable [{idx}] {title}: {url}")
PY

trap - EXIT

echo "Done. Downloaded ${download_total} thumbnails with ${failures} failures."
echo "Generated:"
echo "  - ${OUTPUT_URLS}"
echo "  - ${OUTPUT_MANIFEST}"
