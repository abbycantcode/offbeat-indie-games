#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
editor="${UNREAL_EDITOR:-$(command -v UnrealEditor || true)}"
if [[ ! -x "$editor" ]]; then
  printf '%s\n' 'Unreal Editor unavailable. Set UNREAL_EDITOR to the Linux UnrealEditor executable.' >&2
  exit 2
fi
[[ -f SourceArt/Station07_WestBank.glb ]] || ./export.sh
python3 ../tools/validate_scenes.py
python3 ../tools/verify_camera.py
mkdir -p Saved
rm -f Saved/StationImport.ok
"$editor" "$PWD/OssuaryLine.uproject" -Unattended -NoSplash -ExecutePythonScript="$PWD/Content/Python/import_stations.py"
test -s Saved/StationImport.ok
