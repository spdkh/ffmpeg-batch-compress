#!/bin/bash

ROOT_DIR="."
ORIGINALS_DIR="./originals"
CRF=22
PRESET="slow"
BITRATE_THRESHOLD=5000000  # 5 Mbps

mkdir -p "$ORIGINALS_DIR"

find "$ROOT_DIR" -maxdepth 2 -type f \( -iname "*.mov" -o -iname "*.mp4" \) | while read -r f; do
  # skip files already in originals folder
  [[ "$f" == *"/originals/"* ]] && continue

  bitrate=$(ffprobe -v error -select_streams v:0 \
    -show_entries stream=bit_rate \
    -of default=noprint_wrappers=1:nokey=1 "$f")

  if [ -z "$bitrate" ] || [ "$bitrate" = "N/A" ]; then
    echo "SKIP (no bitrate info): $f"
    continue
  fi

  if [ "$bitrate" -gt "$BITRATE_THRESHOLD" ]; then
    echo "COMPRESSING: $f ($(( bitrate / 1000 )) kbps)"

    dir=$(dirname "$f")
    base=$(basename "$f")
    name="${base%.*}"
    ext="${base##*.}"
    temp_out="${dir}/${name}_compressed.${ext}"

    ffmpeg -i "$f" -c:v libx265 -crf "$CRF" -preset "$PRESET" -c:a copy "$temp_out" -y

    if [ $? -eq 0 ]; then
      mv "$f" "$ORIGINALS_DIR/"
      mv "$temp_out" "$f"
      echo "DONE: $f -> original moved to $ORIGINALS_DIR/"
    else
      echo "FAILED: $f (keeping original)"
      rm -f "$temp_out"
    fi
  else
    echo "SKIP ($(( bitrate / 1000 )) kbps <= threshold): $f"
  fi
done
