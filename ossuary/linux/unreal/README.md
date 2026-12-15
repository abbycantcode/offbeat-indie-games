# Station environments for Unreal Editor

**Status** — Seven assembled glTF scenes were exported from the running campaign and checked independently by importing them into Blender. The camera data passed the projection checks. The Unreal Editor script is untested. No Unreal Editor installation was present, and [Epic’s Linux download process](https://dev.epicgames.com/documentation/en-us/unreal-engine/linux-development-quickstart-for-unreal-engine) requires a signed-in account.

This is an environment project for Unreal Engine 5.7. The playable Linux game uses Godot. These scenes capture the geometry and point lights at each station, including the service wings, rails, surrounding city, station props, posed patrols and the Kiln Host in Furnace. They contain 4,356 painted mesh placements and 96 lights in total. The custom wet surface, fog, screen effects, AI, animations, UI, collision and campaign logic belong to the Godot project.

## Contents

- `OssuaryLine.uproject` enables the editor Python and Interchange plugins.
- `SourceArt/Station*.glb` holds the seven station scenes in metres with glTF vertex colours and punctual lights. Each scene has its own coordinate origin at the stop. Opening a GLB in Blender is a quick way to inspect the geometry.
- `SourceArt/Arrivals.json` contains 828 sampled frames from the live arrival cameras. The frame rate is 30 fps. Source eye and target positions use station-local glTF coordinates. The vertical fields of view match the game.
- `Content/Python/line_camera.py` uses named imported landmarks to determine the axis conversion. The import stops if the measured geometry has the wrong scale or an unknown orientation.
- `Content/Python/import_stations.py` is designed to create one level per station under `/Game/Line/`, import the scene, add a sky, directional light, fog and player start, then create and save an autoplay [Level Sequence](https://dev.epicgames.com/documentation/en-us/unreal-engine/python-scripting-in-sequencer-in-unreal-engine) per map. Each sequence binds a movable camera, transform channels and a camera cut track. The intended editor API is [InterchangeManager](https://dev.epicgames.com/documentation/en-us/unreal-engine/python-api/class/InterchangeManager?application_version=5.7).

## Import

Extract the whole environment archive and keep its directory structure. Run the following from the folder containing the project file with a local Unreal Editor installation.

```bash
UNREAL_EDITOR="/path/to/Engine/Binaries/Linux/UnrealEditor" ./import.sh
```

The script runs the GLB validator before starting the editor. On a successful pass it writes `Saved/StationImport.ok`. First open `/Game/Line/Station01_Cistern/L_Station01_Cistern` in the editor. Open the corresponding `LS_Station01_Cistern` sequence to inspect the 114 camera keys and use Play in Editor to check playback. Check the vertex colour material, scale, rails and imported lights before using the other maps. The tracks move the camera only. The characters, suspended coats and the signal gantry in these exported geometry snapshots are static. If a partially imported level exists, work from a clean project copy to avoid overwriting local edits.

## Source checkout

The generated GLBs ship in the environment archive. To regenerate them from source, run `./unreal/export.sh` from `ossuary/linux` with a working graphics display. The scene exporter reads live MultiMesh transforms. A headless renderer omits placements. Recheck all seven files with the following command from that same directory.

```bash
python3 tools/verify_camera.py
blender -b --factory-startup --python-exit-code 1 --python tools/blender_review.py
```

Use `-- --save-scenes` at the end of the Blender command to write editable Blender scenes with keyed cameras in `atelier/Stations`. Keep edits in separate files before regenerating. The packaged project also includes the editable `atelier/Aftergrowth.blend` model library.
