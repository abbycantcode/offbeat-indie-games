#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
mkdir -p .cache game/models ../dist
for kit in line props depths interiors fungal revenant; do
  if [ ! -e game/models/"$kit".glb ] || [ art/"$kit".glb -nt game/models/"$kit".glb ]; then
    node_modules/.bin/gltf-transform copy art/"$kit".glb game/models/"$kit".glb
  fi
done
python3 tools/web_stage.py
godot --headless --path .cache/browser --import >.cache/import.log 2>&1 || { cat .cache/import.log; exit 1; }
if grep -q '^process/size_limit=0' .cache/browser/media/*.jpg.import; then
  python3 tools/web_stage.py
  godot --headless --path .cache/browser --import >>.cache/import.log 2>&1
fi
godot --headless --path .cache/browser --export-release Web "$PWD/.cache/line.html" >.cache/export.log 2>&1 || { cat .cache/export.log; exit 1; }
if grep -Eh 'ERROR:|Parse Error|SCRIPT ERROR' .cache/{import,export}.log; then exit 1; fi
python3 tools/package.py
