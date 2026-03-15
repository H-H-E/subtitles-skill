#!/usr/bin/env bash
# Subtitle search and download script
# Usage: ./subtitles.sh <query> <language> [--output-dir /path]

set -euo pipefail

OPENSUBTITLES_KEY="${OPENSUBTITLES_KEY:-}"

search_query=""
language="en"
output_dir=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --output-dir)
      output_dir="$2"
      shift 2
      ;;
    -*)
      echo "Error: Unknown option $1" >&2
      exit 1
      ;;
    *)
      if [ -z "$search_query" ]; then
        search_query="$1"
      elif [ -z "$language" ]; then
        language="$2"
        shift
      fi
      shift
      ;;
  esac
done

if [ -z "$search_query" ]; then
  echo "Usage: $0 <query> [language] [--output-dir /path]"
  echo "Example: $0 \"Inception 2010\" en"
  exit 1
fi

output_dir="${output_dir:-$HOME/Downloads}"

echo "Searching for subtitles: '$search_query' (language: $language)"

# Search OpenSubtitles API
if [ -n "$OPENSUBTITLES_KEY" ]; then
  results=$(curl -s -G "https://api.opensubtitles.com/api/v1/subtitles" \
    --data-urlencode "query=$search_query" \
    -d "languages=$language" \
    -d "limit=10" \
    -H "Api-Key: $OPENSUBTITLES_KEY" 2>/dev/null || echo '{"data":[]}')
else
  # Fallback: use opensubtitles.org search (no API key, rate limited)
  results=$(curl -s -G "https://www.opensubtitles.com/api/v1/subtitles" \
    --data-urlencode "query=$search_query" \
    -d "languages=$language" \
    -d "limit=10" 2>/dev/null || echo '{"data":[]}')
fi

echo "$results" | jq -r '.data[]? | "\(.attributes.preferred_track // "N/A") | \(.attributes.release) | \(.attributes.files[0].file_id // "N/A")"' 2>/dev/null || echo "No results found"

# Extract first result
file_id=$(echo "$results" | jq -r '.data[0].attributes.files[0].file_id' 2>/dev/null || true)

if [ -z "$file_id" ] || [ "$file_id" = "null" ]; then
  echo "No subtitles found. Try different keywords or language."
  exit 1
fi

echo "Found subtitle! File ID: $file_id"

# Download subtitle
if [ -n "$OPENSUBTITLES_KEY" ]; then
  download_url="https://api.opensubtitles.com/api/v1/download?file_id=$file_id"
  headers=(-H "Api-Key: $OPENSUBTITLES_KEY")
else
  download_url="https://www.opensubtitles.com/download/$file_id"
  headers=()
fi

filename="$output_dir/subtitle_${file_id}.srt"
curl -sfL "${headers[@]}" -o "$filename" "$download_url" 2>/dev/null && echo "Downloaded: $filename" || echo "Download failed"
