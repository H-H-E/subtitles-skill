#!/usr/bin/env bash
# Subscene scraper - NO API KEY REQUIRED
# Usage: ./subscene.sh "movie title" [language]

set -euo pipefail

query="${1:-}"
lang="${2:-en}"

if [ -z "$query" ]; then
  echo "Usage: $0 \"movie title\" [language]"
  echo "Example: $0 \"Inception 2010\" en"
  exit 1
fi

output_dir="${3:-$HOME/Downloads}"

echo "Searching Subscene for: '$query' (lang: $lang)"

# Subscene search URL
search_url="https://www.subscene.com/subtitles/searchbytitle"

# Search and extract results
results=$(curl -s -G "$search_url" \
  --data-urlencode "query=$query" | \
  grep -oP 'href="/subtitle/[^"]+' | \
  sed 's|href="||' | \
  sort -u | \
  head -10)

if [ -z "$results" ]; then
  echo "No results found on Subscene"
  exit 1
fi

echo "Found subtitles:"
id=1
echo "$results" | while read -r line; do
  title=$(curl -s "https://www.subscene.com$line" | grep -oP '<h2[^>]*>([^<]+)' | head -1 | sed 's/<[^>]*>//g')
  echo "$id) https://www.subscene.com$line"
  ((id++)) || true
done

echo ""
echo "To download: Visit the URL and use the download button"
echo "Or manually: curl -L -o subtitle.zip \"https://www.subscene.com$results\""
