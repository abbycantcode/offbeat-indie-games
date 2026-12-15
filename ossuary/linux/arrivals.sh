#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p logs/stops verification
temp="$(mktemp -d "$PWD/logs/cinematics.XXXXXXXX")"
trap 'rm -rf "$temp"' EXIT
export OSSUARY_CHECK=1 STILLS="$PWD/logs/stops" XDG_DATA_HOME="$temp"
cp -u src/* game/
args=(--audio-driver Dummy)
if [[ ${1:-} == --movie ]]; then
  export ARRIVAL_MOVIE=1
  args=(--write-movie "$temp/arrivals.avi")
fi
timeout 240 godot --path game --resolution 1280x720 --fixed-fps 30 --disable-vsync "${args[@]}" -s ../tools/arrivals.gd >logs/arrivals.log 2>&1 || { tail -30 logs/arrivals.log; exit 1; }
if grep -E 'ERROR|^FAIL' logs/arrivals.log; then exit 1; fi
grep '^PASS' logs/arrivals.log
if [[ ${1:-} == --movie ]]; then
  ffmpeg -nostdin -v error -y -i "$temp/arrivals.avi" -c:v libx264 -threads 5 -preset fast -crf 17 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart "$temp/arrivals.mp4"
  mv "$temp/arrivals.mp4" verification/Arrivals.mp4
else
  ffmpeg -nostdin -v error -pattern_type glob -i 'logs/stops/stop*.jpg' -vf 'scale=416:234,tile=3x7' -frames:v 1 -q:v 2 -y logs/arrivals.jpg
fi
