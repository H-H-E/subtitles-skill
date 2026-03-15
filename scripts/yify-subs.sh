#!/usr/bin/env bash
# YIFY Subtitles Downloader - FREE
# Usage: ./yify-subs.sh "movie title"

set -euo pipefail

query="${1:-}"

if [ -z "$query" ]; then
  echo "Usage: $0 \"movie title\""
  echo "Example: $0 \"Inception\""
  exit 1
fi

output_dir="${2:-$HOME/Downloads}"

echo "Searching YIFY for: '$query'"

# YIFY API (unofficial but works)
results=$(curl -s "https://yts.mx/api/v2/list_movies.json?query_term=$query&limit=5" | jq -r '.data.movies[]? | "\(.title) (\(.year)) - \(.rating)/10 | IMDB: \(.imdb_code)"')

if [ -z "$results" ]; then
  echo "No results found"
  exit 1
fi

echo "$results"

# Get IMDB code
imdb_code=$(curl -s "https://yts.mx/api/v2/list_movies.json?query_term=$query&limit=1" | jq -r '.data.movies[0].imdb_code')

if [ -n "$imdb_code" ] && [ "$imdb_code" != "null" ]; then
  echo ""
  echo "Found: $imdb_code"
  echo "Downloading subtitles..."
  
  # YIFY subtitle page
  sub_page=$(curl -s "https://www.yifysubtitles.org/subtitle/$imdb_code")
  
  # Extract available languages
  echo "$sub_page" | grep -oP '/subtitle/[a-z0-9-]+' | head -20 | while read -r line; do
    lang=$(echo "$line" | grep -oP '[a-z]+$' | head -1)
    echo "- $lang"
  done
  
  echo ""
  echo "Manual download: https://www.yifysubtitles.org/subtitle/$imdb_code"
fi
