#!/usr/bin/env bash
# Re-run the command-line ending in a time-compressed movie export. Exercise
# command-line audio teardown in addition to the normal title screen flow.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p logs
work="$(mktemp -d "$PWD/logs/reel-qa.XXXXXXXX")"
trap 'rm -rf "$work"' EXIT
for i in 1 2 3; do
  log="logs/reel-$i.log"
  XDG_DATA_HOME="$work" timeout 125 ../../The-Ossuary-Line.x86_64 --verbose --resolution 320x180 --write-movie "$work/$i.avi" --fixed-fps 10 --disable-vsync -- --reel >"$log" 2>&1
  if grep -E 'in use at exit|Leaked instance:|^ERROR:|SCRIPT ERROR' "$log"; then exit 1; fi
  grep -q 'recorded in' "$log"
  test -s "$work/$i.avi"
  printf 'PASS exported trailer and released audio on exit %d\n' "$i"
done
