#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p logs
tmp="$(mktemp -d "$PWD/logs/ue.XXXXXXXX")"
trap 'rm -rf "$tmp"' EXIT
name=The-Ossuary-Line-Unreal-Scenes.zip
python3 tools/validate_scenes.py
python3 -m py_compile unreal/Content/Python/*.py
python3 tools/verify_camera.py
zip -q "$tmp/$name" unreal/{OssuaryLine.uproject,README.md,import.sh,Config/DefaultEngine.ini,Content/Python/*.py,SourceArt/Station*.glb,SourceArt/Arrivals.json} tools/{validate_scenes.py,blender_review.py,verify_camera.py} atelier/Aftergrowth.blend
unzip -q "$tmp/$name" -d "$tmp/copy"
python3 "$tmp/copy/tools/validate_scenes.py"
python3 "$tmp/copy/tools/verify_camera.py"
mv "$tmp/$name" ../../
sha256sum "../../$name"
