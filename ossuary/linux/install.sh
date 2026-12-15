#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ -x ./The-Ossuary-Line.x86_64 ]]; then
  root="$PWD"
  icon="$PWD/line-icon.svg"
else
  root="$(cd ../.. && pwd)"
  icon="$PWD/media/line-icon.svg"
fi
[[ -x "$root/The-Ossuary-Line.x86_64" && -s "$icon" ]]
dest="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
mkdir -p "$dest"
entry="$dest/the-ossuary-line.desktop"
cat >"$entry" <<DESKTOP
[Desktop Entry]
Type=Application
Name=The Ossuary Line
Comment=Take the last draisine home to West Bank
Exec="$root/The-Ossuary-Line.x86_64"
Icon=$icon
Terminal=false
Categories=Game;ActionGame;
StartupNotify=false
DESKTOP
if command -v desktop-file-validate >/dev/null; then desktop-file-validate "$entry"; fi
printf 'Installed %s\n' "$entry"
