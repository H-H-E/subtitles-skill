#!/usr/bin/env bash
# Auto-pair subtitles with video files
# Usage: ./pair-subtitles.sh [--videos-dir /path] [--subs-dir /path]

set -euo pipefail

videos_dir="${1:-$HOME/Downloads}"
subs_dir="${1:-$HOME/Downloads}"

# Find all video files
videos=$(find "$videos_dir" -type f \( -name "*.mkv" -o -name "*.mp4" -o -name "*.avi" -o -name "*.mov" \) 2>/dev/null)

# Find all subtitle files
subs=$(find "$subs_dir" -type f \( -name "*.srt" -o -name "*.sub" -o -name "*.ass" \) 2>/dev/null)

echo "Videos found: $(echo "$videos" | wc -l)"
echo "Subtitles found: $(echo "$subs" | wc -l)"
echo ""

pair_count=0

# Match by filename base
while IFS= read -r video; do
  video_base=$(basename "$video" | sed 's/\.[^.]*$//')
  
  while IFS= read -r sub; do
    sub_base=$(basename "$sub" | sed 's/\.[^.]*$//')
    
    # Check if bases match (fuzzy)
    if [[ "${video_base,,}" == *"${sub_base,,}"* ]] || [[ "${sub_base,,}" == *"${video_base,,}"* ]]; then
      video_ext="${video##*.}"
      new_sub="${video%.*}.srt"
      
      if [ "$sub" != "$new_sub" ]; then
        cp "$sub" "$new_sub" 2>/dev/null && echo "✓ Paired: $new_sub"
        ((pair_count++)) || true
      fi
    fi
  done <<< "$subs"
done <<< "$videos"

echo ""
echo "Paired $pair_count subtitle files"
