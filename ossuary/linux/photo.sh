#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p logs
profile="$(mktemp -d "$PWD/logs/photo.XXXXXXXX")"
trap 'rm -rf "$profile"' EXIT
export OSSUARY_CHECK=1 STILLS="$PWD/verification" XDG_DATA_HOME="$profile"
mkdir -p "$STILLS" "$XDG_DATA_HOME"
cp -u src/* game/
godot --path game --audio-driver Dummy --resolution 1280x720 -s ../tools/photo.gd >logs/photo.log 2>&1
grep -E 'saved|[Ee]rror|WARNING|AMD ' logs/photo.log | head -60
