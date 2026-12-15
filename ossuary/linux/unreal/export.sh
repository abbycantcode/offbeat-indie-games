#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
./build.sh --prepare
mkdir -p unreal/SourceArt logs
PLATES="$PWD/unreal/SourceArt" XDG_DATA_HOME="$PWD/logs/art" OSSUARY_CHECK=1 godot --audio-driver Dummy --resolution 640x360 --path game -s ../tools/station_plates.gd >logs/plates.log 2>&1
if grep -E 'SCRIPT ERROR|ERROR:' logs/plates.log; then exit 1; fi
cat logs/plates.log
PLATES="$PWD/unreal/SourceArt" godot --headless --path game -s ../tools/camera_paths.gd
python3 tools/validate_scenes.py
python3 tools/verify_camera.py
