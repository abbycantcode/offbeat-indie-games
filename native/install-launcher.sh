#!/usr/bin/env bash
set -eu
root="$(cd "$(dirname "$0")/.." && pwd)"
exe="$root/Borrowed-Air.x86_64"
test -x "$exe"
app_dir="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
mkdir -p "$app_dir"
desktop="$app_dir/borrowed-air.desktop"
cat > "$desktop" <<ENTRY
[Desktop Entry]
Type=Application
Name=Borrowed Air
Comment=Dive into Low Quay and restore the air lines
Exec="$exe"
Icon=$root/native/game/air.svg
Terminal=false
Categories=Game;AdventureGame;
StartupWMClass=Borrowed Air
ENTRY
if command -v desktop-file-validate >/dev/null; then desktop-file-validate "$desktop"; fi
printf 'Installed %s\n' "$desktop"
