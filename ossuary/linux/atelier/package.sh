#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p logs
tmp="$(mktemp -d "$PWD/logs/blend.XXXXXXXX")"
trap 'rm -rf "$tmp"' EXIT
name=The-Ossuary-Line-Blender.zip
scenes=(atelier/Stations/Station*.blend)
[[ ${#scenes[@]} == 7 ]]
zip -q -0 "$tmp/$name" atelier/README.md atelier/Aftergrowth.blend "${scenes[@]}"
unzip -tq "$tmp/$name"
mv "$tmp/$name" ../../
sha256sum "../../$name"
