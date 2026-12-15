#!/bin/bash
set -eu
cd "$(dirname "$0")/../game"
export SHOTS="$(cd .. && pwd)/.cache/checks"
export XDG_DATA_HOME="$(cd .. && pwd)/.cache/testhome"
mkdir -p "$SHOTS" "$XDG_DATA_HOME/godot/app_userdata/Borrowed Air/shader_cache"
test_log="$XDG_DATA_HOME/godot/app_userdata/Borrowed Air/logbook.cfg"
if test -f "$test_log"; then unlink "$test_log"; fi
godot --audio-driver Dummy --verbose --quit-after 1200 -s ../tools/inspect.gd
