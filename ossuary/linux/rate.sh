#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p logs
profile="$(mktemp -d "$PWD/logs/rate.XXXXXXXX")"
trap 'rm -rf "$profile"' EXIT
export OSSUARY_CHECK=1 XDG_DATA_HOME="$profile"
mkdir -p "$XDG_DATA_HOME"
cp -u src/* game/
godot --path game --audio-driver Dummy --resolution 1280x720 --disable-vsync -s ../tools/rate.gd >logs/rate.log 2>&1
cat logs/rate.log
