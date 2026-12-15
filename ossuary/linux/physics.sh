#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p logs
profile="$(mktemp -d "$PWD/logs/physics.XXXXXXXX")"
trap 'rm -rf "$profile"' EXIT
export OSSUARY_CHECK=1 STILLS="$PWD/logs" XDG_DATA_HOME="$profile"
cp -u src/* game/
timeout 30 godot --path game --audio-driver Dummy --fixed-fps 60 --resolution 1280x720 -s ../tools/physics.gd >logs/physics.log 2>&1
grep '^PASS' logs/physics.log
if grep -E '^FAIL|ERROR:|WARNING:' logs/physics.log; then exit 1; fi
