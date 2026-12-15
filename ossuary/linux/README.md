# The Ossuary Line for Linux

[Player guide and controls](PLAY.md) · [Verification](verification/README.md) · [Art and audio credits](CREDITS.md)

![Approaching Cistern along the flooded viaduct](verification/relief.jpg)

## Play

Extract the [Linux x86-64 download](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/The-Ossuary-Line-Linux-x86_64.tar.gz) and open `The-Ossuary-Line.x86_64`. The portable archive contains the player guide, launcher installer, checksums and license notices. Run `./install.sh` from the extracted folder to add an Applications menu entry.

The native Godot 4.8 build runs the original campaign with a desktop interface. Linux saves use their own profile. The published web edition and browser saves are independent.

![A Listener on the platform](verification/rosette.jpg)

## On the line

The train rounds the relief siding as the rooks lift off. There are cracked windows, broken seats, grab loops, trailing growth and a single working headlight. Water wagons and loading cranes appear on the industrial stretches. Rain makes rings in the pools under the station lights. A missing-person board stands under its own strip light.

[The passenger car](verification/relief.jpg) · [Water wagon](verification/siding.jpg) · [Names at Cistern](verification/names.jpg)

Three Listener faces share the campaign's patrol logic. Rosette has two sets of moving, folded gills. Brine has a coral crown and an uneven, dragging stride. The original Receiver and red-crowned Warden remain in the rotation. Hands curl during a windup and the neck recoils separately from the shoulders. A defeated patrol hands that pose to the physics engine.

[Rosette](verification/rosette.jpg) · [Brine](verification/brine.jpg) · [Receiver](verification/receiver.jpg) · [Warden](verification/warden.jpg)

The spare hand brings a luminous charge into view. When the Choir hits a cluster, arcs connect the affected creatures. The view model recoils independently of the aiming ray. Surface hits leave rings of scorched material aligned to the collision geometry, with sound at the point of impact.

![The Choir jumping between two Listeners](verification/current.jpg)

New profiles start on Auto graphics. On a large display, the game reserves full output resolution for the interface and starts with a 900-line 3D budget. The frame-time controller has six resolution levels. It drops one after sustained misses and waits for nine stable measurement windows before trying to move back up. Fixed graphics modes and existing preferences are preserved.

## Campaign and production

- The title panorama and cab have animated weather, glass refraction and parallax. The desktop HUD, interlocks, pause menu, crew ledger, settings, local journal and mixer run inside the game.
- The expanded Blender kit includes a rain catchment, abandoned work coats, memorial drawers, a ward cart, Vale’s peach tree and a bank of porcelain relays. The new city façades, broken windows, trailing foliage, suspended cable trays, overhead haze and wet concrete carry through the trip.
- Listeners have a new fungal face and a listening tic. The Wardens carry a split red crown. Tissue grows between the Kiln Host’s petals. Falling patrols transition from their animated poses to ten connected Jolt bodies. Debris and ejections use the station collision geometry.
- Vale has twelve new recordings, including one for each ending. Positional sounds, weather, cab speed, pursuit, interiors and the intake hall change the mix. **Transmission** is an eight-shot, real-time sequence. The title menu plays it from the game world without modifying the player's save.

## Arrival shots

Each time the cab stops, a brief shot connects a detail in Vale’s transmission to the station ahead. **E** or controller **X** leaves the cab immediately. Use **Station arrivals** in Settings to disable the shots. Six relay indicators light in sequence at West Bank. Four mechanical drums flip from HOLD to OPEN in time with the motor and latches.

![The line reopens at West Bank](verification/west-bank.jpg)

The [Blender files](atelier/README.md) include a 47-module modelling library and seven assembled station scenes with animated cameras. Get the [Blender archive](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/The-Ossuary-Line-Blender.zip) or the [Unreal scene archive](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/The-Ossuary-Line-Unreal-Scenes.zip).

## Edit in Godot

Extract the [editable Godot project](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/The-Ossuary-Line-Godot.zip), import its `project.godot` in Godot 4.8 and press F5. This independent snapshot uses the profile `The Ossuary Line - Editor` to keep editor playtests separate from the installed game. The native scripts, shaders, sounds and 3D models are all included. Regenerate this archive with `./editor-pack.sh` after building.

## Build

Run the following from this directory with Godot 4.8 stable and the matching Linux export templates. The original six compressed kits can be decoded with the project’s Node and npm dependencies. The native kit, audio, typefaces and surface maps are already staged in source form in `media/`.

```bash
./build.sh
./package.sh
./install.sh
```

`build.sh` assembles the generated project under `game/`, runs imports and tests, then places the executable two directories above this file. `--prepare` stops after imports. Edit `src/` and the shared campaign in `../game/`. The only shared entry points added to `line.gd` are frame dispatch and state publication. Leave the generated project out of version control.

To rebuild the native mesh kit, run `./build.sh --art` with Blender 4.0.2. To make a new copy of the organised [Blender scene](atelier/Aftergrowth.blend), run `blender -b --factory-startup --python-exit-code 1 --python tools/bench.py` after that build. This replaces the generated scene, so keep hand edits in a separate file. The Blender library uses painted corners and the same physical scale as the game. The runtime adds the surface shaders and rig animation.

Run `./atelier/export.sh` in a graphics session to rebuild and verify all seven animated Blender scenes. The script uses a separate Blender process with factory startup and does not touch an open modelling session.
