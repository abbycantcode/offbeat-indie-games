#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p .cache game/kit game/media
if [[ "${1:-}" != --export-only ]]; then
  if ! [[ -d ../dive/node_modules/three && -d ../dive/node_modules/esbuild ]]; then
    (cd ../dive && npm ci --no-audit --no-fund)
  fi
  cp ../dive/materials/*.webp ../borrowed-air/type/* ../borrowed-air/three-license.txt game/media/
  node tools/bake.mjs
  python3 tools/foley.py
  python3 tools/optics.py
  (cd game && godot --headless -s ../tools/field.gd && godot --headless -s ../tools/pack.gd)
  godot --headless --path game --import > .cache/import.log 2>&1
  sed -i 's/^mipmaps\/generate=false/mipmaps\/generate=true/' game/media/*.webp.import
fi
godot --headless --path game --import > .cache/import.log 2>&1
if grep -E 'SCRIPT ERROR|^ERROR:' .cache/import.log; then exit 1; fi
(cd game && godot --headless -s ../tools/check.gd)
# Build alongside the installed copy so an open dive keeps its original data.
out="$(mktemp -d "$PWD/.cache/release.XXXXXX")"
godot --headless --path game --export-release Linux "$out/Borrowed-Air.x86_64" > .cache/release.log 2>&1 || { tail -50 .cache/release.log; exit 1; }
if grep -E 'SCRIPT ERROR|^ERROR:' .cache/release.log; then exit 1; fi
chmod +x "$out/Borrowed-Air.x86_64"
mv "$out/Borrowed-Air.x86_64" ../Borrowed-Air.x86_64
rmdir "$out"
file ../Borrowed-Air.x86_64
