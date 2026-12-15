#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p game/{models,sound,media} logs ../.cache
[[ -x ../node_modules/.bin/gltf-transform ]] || (cd .. && npm ci --no-audit --no-fund)
if [[ ${1:-} == --art ]]; then
  blender -b --factory-startup --python-exit-code 1 --python tools/aftergrowth.py >logs/atelier.log
fi
for id in line props depths interiors fungal revenant; do
  if [[ ! -s game/models/$id.glb || ../art/$id.glb -nt game/models/$id.glb ]]; then
    if [[ -s ../game/models/$id.glb && ../game/models/$id.glb -nt ../art/$id.glb ]]; then
      cp ../game/models/$id.glb game/models/
    else
      ../node_modules/.bin/gltf-transform copy ../art/$id.glb game/models/$id.glb
    fi
  fi
done
cp -u ../game/*.{gd,tscn,webp} ../game/glow.gdshader game/
cp -u ../web/sound/*.mp3 game/sound/
cp -u ../web/{ref?-?.webp,seal.svg,godot-license.txt} media/* game/media/
for family in anton barlow-condensed ibm-plex-mono; do
  cp -u "../node_modules/@fontsource/$family/LICENSE" "game/media/$family.txt"
done
cp -u src/* game/
run_editor() {
  local log="logs/$1.log"
  shift
  godot --headless --path game "$@" > "$log" 2>&1 || { tail -60 "$log"; exit 1; }
  if grep -E 'SCRIPT ERROR|ERROR:|Parse Error' "$log"; then exit 1; fi
}
run_editor import --import
if grep -q '^mipmaps/generate=false' game/media/*.jpg.import; then
  sed -i 's/^mipmaps\/generate=false/mipmaps\/generate=true/' game/media/*.jpg.import
  run_editor textures --import
fi
if [[ ${1:-} == --prepare ]]; then exit; fi
./test.sh
stage="$(mktemp -d "$PWD/../.cache/linux.XXXXXXXX")"
name=The-Ossuary-Line.x86_64
run_editor export --export-release Linux "$stage/$name"
chmod +x "$stage/$name"
mv "$stage/$name" ../../"$name"
rmdir "$stage"
file ../../"$name"
