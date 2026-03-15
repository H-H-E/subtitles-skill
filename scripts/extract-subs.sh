#!/usr/bin/env bash
# Extract embedded subtitles from video files using yt-dlp - FREE
# Usage: ./extract-subs.sh "/path/to/video.mkv" [language]

set -euo pipefail

video="${1:-}"
lang="${2:-en}"

if [ -z "$video" ]; then
  echo "Usage: $0 \"/path/to/video.mkv\" [language]"
  echo "Examples:"
  echo "  $0 \"/home/user/movie.mkv\"           # Extract English subs"
  echo "  $0 \"/home/user/movie.mkv\" es        # Extract Spanish subs"
  echo "  $0 \"/home/user/movie.mkv\" all       # Extract all available"
  exit 1
fi

if [ ! -f "$video" ]; then
  echo "Error: File not found: $video"
  exit 1
fi

base="${video%.*}"
output_dir=$(dirname "$video")

echo "Video: $video"
echo ""

# List available subtitles
echo "Available subtitles:"
yt-dlp --list-subs "$video" 2>/dev/null || echo "No subs found"

echo ""
echo "Extracting subtitles..."

if [ "$lang" = "all" ]; then
  # Extract all available
  yt-dlp --write-subs --skip-download -o "$output_dir/%(title)s" "$video"
else
  # Extract specific language
  yt-dlp --write-subs --sub-lang "$lang" --skip-download -o "$output_dir/%(title)s" "$video"
fi

echo ""
echo "Extracted subtitles saved to: $output_dir"
