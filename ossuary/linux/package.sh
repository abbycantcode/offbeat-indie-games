#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p logs
tmp="$(mktemp -d "$PWD/logs/bundle.XXXXXXXX")"
trap 'rm -rf "$tmp"' EXIT
root="$tmp/The-Ossuary-Line"
mkdir -p "$root/licenses"
cp -p ../../The-Ossuary-Line.x86_64 install.sh PLAY.md CREDITS.md media/line-icon.svg "$root/"
cp game/media/{godot-license,anton,ibm-plex-mono,barlow-condensed}.txt "$root/licenses/"
(cd "$root" && sha256sum The-Ossuary-Line.x86_64 install.sh PLAY.md CREDITS.md line-icon.svg licenses/* >SHA256SUMS)
name=The-Ossuary-Line-Linux-x86_64.tar.gz
tar -C "$tmp" -czf "$tmp/$name" The-Ossuary-Line
mkdir "$tmp/verify"
tar -C "$tmp/verify" -xzf "$tmp/$name"
(cd "$tmp/verify/The-Ossuary-Line" && test -x The-Ossuary-Line.x86_64 && sha256sum -c SHA256SUMS && XDG_DATA_HOME="$tmp/test-profile" ./install.sh)
mv "$tmp/$name" ../../
sha256sum "../../$name"
