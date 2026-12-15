#!/usr/bin/env bash
# Assemble an independent editor snapshot. Do not include caches or player data.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p logs
tmp="$(mktemp -d "$PWD/logs/edit.XXXXXXXX")"
trap 'rm -rf "$tmp"' EXIT
name='The-Ossuary-Line-Godot'
root="$tmp/$name"
mkdir -p "$root"
tar -C game --exclude=.godot -cf - . | tar -C "$root" -xf -
cp CREDITS.md PLAY.md "$root/"
sed -i 's|^export_path=.*|export_path="../Ossuary-Preview.x86_64"|' "$root/export_presets.cfg"
sed -i 's|^config/custom_user_dir_name=.*|config/custom_user_dir_name="The Ossuary Line - Editor"|' "$root/project.godot"
cat > "$root/README.md" <<'MD'
# The Ossuary Line · editable snapshot

Extract the folder, import `project.godot` in Godot 4.8 and run the project with F5. The first import rebuilds the local graphics cache. The entry scene is `desktop.tscn`. This copy saves to its own profile so testing changes leaves a regular Linux playthrough intact.

Edit the scripts and shaders alongside the project file. The assembled station models are in `models/`. The additional Blender kit lives in `media/aftergrowth.glb`. The game instantiates the modules at runtime.

For Linux export use matching 4.8 export templates. The preset writes `Ossuary-Preview.x86_64` next to the project folder. See [PLAY.md](PLAY.md) for controls and [CREDITS.md](CREDITS.md) for asset and audio information.
MD
(cd "$tmp" && zip -qr "$name.zip" "$name")
unzip -tq "$tmp/$name.zip"
export XDG_DATA_HOME="$tmp/profile"
godot --headless --path "$root" --import >logs/edit-import.log 2>&1
timeout 70 godot --headless --path "$root" --fixed-fps 30 -- --reel >logs/edit-launch.log 2>&1
if grep -E 'ERROR:|SCRIPT ERROR|Parse Error' logs/edit-{import,launch}.log; then exit 1; fi
echo 'PASS Standalone Godot project imported and launched with empty caches'
mv "$tmp/$name.zip" ../../
