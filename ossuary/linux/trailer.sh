#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p logs verification
output="$(mktemp -d "$PWD/logs/film.XXXXXXXX")"
trap 'rm -rf "$output"' EXIT
XDG_DATA_HOME="$output" timeout 240 ../../The-Ossuary-Line.x86_64 --verbose --resolution 1280x720 --write-movie "$output/line.avi" --fixed-fps 30 --disable-vsync -- --reel >logs/capture.log 2>&1
if grep -E 'ERROR:|Parse Error|SCRIPT ERROR' logs/capture.log; then exit 1; fi
ffmpeg -nostdin -v error -y -i "$output/line.avi" -t 36 -c:v libx264 -threads 6 -preset fast -crf 17 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart "$output/transmission.mp4"
ffprobe -v error -show_entries stream=codec_name,width,height,duration -of compact "$output/transmission.mp4"
mv "$output/transmission.mp4" verification/Transmission.mp4
