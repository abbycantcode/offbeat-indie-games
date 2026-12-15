# Borrowed Air for Linux

[Download Borrowed Air for Linux](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/Borrowed-Air-Linux-x86_64.tar.gz), extract the archive and open `Borrowed-Air.x86_64`. The executable contains the Godot runtime and all game data. It runs offline on x86-64 Linux with a Vulkan graphics driver. You can copy the executable on its own.

```sh
./Borrowed-Air.x86_64
```

If a file transfer strips the executable bit, restore it with `chmod +x Borrowed-Air.x86_64`. Use `native/install-launcher.sh` from the project root to install the per-user applications entry again after moving this checkout.

![Low Quay seen through the diver’s visor](verification/quay.png)

## First crossing

Choose **Start dive**, **Low Quay**, then **Enter water**. Follow the mint diamond to the west relay. Your damaged line starts with 60 seconds. A nearby amber wheel at flat 6B belongs to Mara. Hold E for air and release at the double knock. The 16 seconds left in the pipe keep her window lit. Holding E again drains her reserve. X returns air. Empty a household and two bubbles escape, each worth ten seconds. The dive log remembers the name even if you restore the reserve.

Bridge both relays and board the rescue sub through its green underside hatch. The later crossings end at the nursery manifold, Saint Orra’s pipe organ and the freight lift.

Complete all four crossings to see the city's ending. The journal, pause menu, chart and field manual stop the oxygen clock. Press M to pin a flat or recorder on your route. As in the browser campaign, death or leaving a crossing restarts that district.

## Beyond the rooftops

Choose **Free dive** to visit any of the four districts with unlimited air and peaceful wildlife. Each district spans 720 × 720 metres. Beyond the original 200 × 200 metre streets the shelf drops into a trench. Watch the depth gauge when you pass under the aqueduct. Hold Shift to cross open water at 26 m/s.

Pin a listening station with M, swim within five metres and hold E. The sun clock, shipwreck, whale skeleton and vent field each carry a different transmission in each district. Revisit recorded messages by selecting a logged site on the chart. Recording all four leaves you free to keep exploring. Esc opens the route back to the main menu.

![The submerged mail steamer seen from the trench](verification/wreck.png)

## Controls

| Key | Action |
| --- | --- |
| Mouse or arrow keys | Look around |
| WASD | Swim relative to the view |
| Space / Q | Rise / sink |
| Shift / C | Burst / silent swimming |
| E / X | Interact or borrow / give air back |
| E at pressure dials | Tap on two separate green passes |
| 1, 2, 3 | Play low, middle and high notes |
| Left click or F | Visor pulse. Hold to repeat |
| R / V | Sonar / bubble decoy |
| J | Journal. Drag to rotate, arrows turn pages |
| M | Chart. Select a destination to pin it |
| Esc, Tab or P | Pause or return |
| H / F12 | Hide the visor / save a clean picture |
| F11 | Toggle full screen |

Hold a harmless species in the sight for 0.82 seconds within 29 m. Three different sightings in a crossing restore a seal and both pulses. A recovered recorder repairs one seal. The red arc marks a pursuing hunter. The Raker and Stinger take one pulse. A Lantern maw needs two. Staying quiet dims the lamp and slows you down.

## Graphics and saves

Moonlight ripples across the surface and fades as you descend. Amber windows, the suit lamp and bioluminescent wildlife light the streets at night.

[View all 12 wildlife journal entries](verification/wildlife.jpg) or [compare the four web districts](verification/web.jpg).

The default is **Balanced** with automatic 3D resolution and a separately drawn interface. Performance mode switches off shadows and glow. Cinematic adds ambient occlusion and 2× multisample antialiasing. Settings also has fixed render scales, an FPS counter, camera sway, mouse sensitivity and sound.

Progress lives in `$XDG_DATA_HOME/godot/app_userdata/Borrowed Air/logbook.cfg`, normally `~/.local/share/godot/app_userdata/Borrowed Air/logbook.cfg`. F12 photographs go into the same folder. District unlocks, best household totals, tapes, sightings, transmissions and preferences persist locally. The Linux logbook starts separately from the browser save.

## Rebuilding

To edit immediately, extract the [editable Godot project](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/Borrowed-Air-Godot.zip), import `project.godot` in Godot 4.8 and press F5. The editor snapshot uses its own save profile.

The build uses Godot 4.8 stable with its matching Linux x86-64 release template, Node.js and npm, Python 3 with NumPy and SciPy, FFmpeg, Bash and standard Linux utilities. From the repository root run the following.

```sh
./native/build.sh
```

The script uses the locked dependencies in `dive/`, bakes the original procedural models and the outer landmarks, generates the sound and water fields, imports the media, runs simulation checks and exports an embedded-pack Linux executable. Generated assets and the binary stay out of Git. To work in the editor, open `native/game/project.godot` after the first build. Use `./native/build.sh --export-only` after changing GDScript or shaders.

- `native/tools/check.gd` steers through the four campaign routes with threats, air and currents enabled. It also checks all 16 station interactions, the reserve stop, draining, returning air and death.
- `./native/tools/show.sh` runs the UI checks on a graphical desktop using an isolated logbook under `native/.cache/`. It saves test captures there. The UI check positions the diver at each landmark to inspect it. The campaign swimming tests run separately.
- `native/game/dive.gd` owns the simulation. `world.gd` places geometry, lighting and animals. `ocean.gd`, `visor.gd` and `sound.gd` handle the player, interface and sound.
- JavaScript runs only while baking meshes. The executable uses GDScript and Vulkan shaders. Material and type credits are in [the original art notes](../dive/ART.md). Godot's notices are in [godot-license.txt](game/godot-license.txt). Font and Three.js notices ship in the game data.
