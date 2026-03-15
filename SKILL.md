---
name: subtitles
description: Find and download subtitles for movies and TV shows - NO API KEY REQUIRED. Uses Subscene scraping, YIFY, embedded subtitle extraction via yt-dlp, and Whisper transcription. Auto-pairs subtitles with video files.
license: MIT
metadata: {"version": "1.1.0", "repository": "https://github.com/H-H-E/codex-mega-git", "openclaw": {"emoji": "📝", "os": ["darwin", "linux", "win32"], "requires": {"bins": ["curl", "bash", "jq", "yt-dlp", "ffmpeg"]}}, "tags": ["subtitles", "srt", "video", "media", "movies", "tv-shows", "free", "no-api-key", "subscene", "whisper"]}
---

# Subtitles Skill (FREE - No API Keys)

Find, download, and auto-pair subtitles for movies and TV shows - completely free.

## Methods (In Priority Order)

### 1. Extract Embedded Subtitles (Best for torrents)
```bash
# Extract all subtitles from video file
yt-dlp --list-subs "video.mkv"

# Download specific language
yt-dlp --write-subs --sub-lang en --skip-download "video.mkv"

# Download & merge into file
yt-dlp --embed-subs --write-subs --sub-lang en -o "video.mkv" "video.mkv"
```

### 2. Subscene Scraping (No API)
```bash
# Search & download from Subscene
./scripts/subscene.sh "movie title" en
```

### 3. YIFY Subtitles (Free)
```bash
./scripts/yify-subs.sh "movie title"
```

### 4. OpenSubtitles Free Tier (Limited)
```bash
# 10 downloads/day free
./scripts/subtitles-free.sh "movie title" en
```

### 5. Whisper Transcription (Generate subtitles)
```bash
# Transcribe video to .srt
./scripts/whisper-sub.sh "/path/to/video.mkv" --language en
```

## Quick Commands

### Find subtitles for latest download
```bash
latest=$(find ~/Downloads -type f \( -name "*.mkv" -o -name "*.mp4" \) -printf '%T+ %p\n' | sort -r | head -1 | cut -d' ' -f2-)
basename "$latest"
```

### Auto-extract from video
```bash
yt-dlp --write-subs --skip-download "video.mkv" -o "subs/%(title)s"
```

### Auto-pair with video
```bash
./scripts/pair-subtitles.sh ~/Downloads
```

## Subscene Script (No API Required)
```bash
#!/bin/bash
# ./scripts/subscene.sh "Movie Name" language

query="$1"
lang="$2"
SEARCH_URL="https://www.subscene.com/subtitles/searchbytitle"

# Search for subtitles
results=$(curl -s "$SEARCH_URL?query=$query" | grep -oP 'href="/subtitle/[^"]+' | head -10)

echo "Results for: $query"
# Extract and display results
curl -s "$SEARCH_URL?query=$query" | grep -oP '<a href="(/subtitle/[^"]+)"[^>]*>([^<]+)' | head -10
```

## Language Codes
| Code | Language | Code | Language |
|------|----------|------|----------|
| en | English | pt | Portuguese |
| es | Spanish | ru | Russian |
| fr | French | ja | Japanese |
| de | German | ko | Korean |
| it | Italian | zh | Chinese |

## Auto-Pair Script
```bash
#!/bin/bash
# Matches subtitles to videos by filename

videos_dir="${1:-$HOME/Downloads}"

find "$videos_dir" -type f \( -name "*.mkv" -o -name "*.mp4" \) | while read video; do
  base=$(basename "$video" | sed 's/\.[^.]*$//')
  
  # Find matching subtitle
  sub=$(find "$videos_dir" -type f -name "*.srt" | grep -i "$base" | head -1)
  
  if [ -n "$sub" ]; then
    new_name="${video%.*}.srt"
    cp "$sub" "$new_name"
    echo "✓ Paired: $new_name"
  fi
done
```

## Example Workflows

### From Torrent Download
1. Movie downloads to ~/Downloads
2. Run: `yt-dlp --write-subs --skip-download "~/Downloads/movie.mkv"`
3. Run: `./scripts/pair-subtitles.sh ~/Downloads`
4. Done - subtitles auto-paired!

### From YouTube
1. `yt-dlp --write-subs --sub-lang en -o "%(title)s" "URL"`
2. SRT saved alongside video

### Generate with Whisper
1. `./scripts/whisper-sub.sh "video.mp4" --language en`
2. Creates "video.srt" with timestamps

## Dependencies
- **yt-dlp** - Extract embedded or download YouTube subs
- **ffmpeg** - Convert subtitle formats
- **curl** - Web scraping
- **jq** - JSON parsing
- **whisper** (optional) - Generate transcriptions

## Install Dependencies
```bash
# yt-dlp
pip install yt-dlp

# Whisper
pip install openai-whisper
```

## Troubleshooting

**No subs found in video:** Video may not have embedded subs - try Subscene or YIFY

**Subscene blocked:** Use VPN or try YIFY/alternative sources

**Whisper slow:** Use smaller model: `--model tiny` or `--model base`

## Sources Used (All Free)
1. Embedded in video file (yt-dlp)
2. Subscene.com (scraping)
3. YIFY (yts-subtitles)
4. OpenSubtitles.com (free tier)
5. Addic7ed (TV shows)
