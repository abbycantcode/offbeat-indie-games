#!/usr/bin/env bash
# Rebuild the seven game scenes and their animated camera keys without using a live Blender instance.
set -euo pipefail
cd "$(dirname "$0")/.."
./build.sh --prepare
export PLATES="$PWD/logs/SourceArt" XDG_DATA_HOME="$PWD/logs/art" OSSUARY_CHECK=1
mkdir -p "$PLATES" "$XDG_DATA_HOME"
godot --audio-driver Dummy --resolution 640x360 --path game -s ../tools/station_plates.gd >logs/plates.log 2>&1
if grep -E 'SCRIPT ERROR|ERROR:' logs/plates.log; then exit 1; fi
cat logs/plates.log
godot --headless --path game -s ../tools/camera_paths.gd
python3 tools/validate_scenes.py
blender -b --factory-startup --python-exit-code 1 --python tools/blender_review.py -- --save-scenes >logs/roundtrip.log 2>&1
grep '^PASS' logs/roundtrip.log
