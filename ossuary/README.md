# The Ossuary Line

A single-player survival horror FPS. West Bank has lost power. The last train is stranded across the river. Restore six elevated stations and complete the 1,344 m loop before the Mycelial Tide takes your cab.

[Play in a browser](https://ossuary.xf1l-labs.si/) · [Native Linux edition](linux/README.md) · [Build and test notes](#build-from-source) · [Verification](verification/README.md)

![Arriving at the overgrown platform at Cistern in Chrome](verification/browser/desk-new-deck.jpg)

## Start the game

Open [The Ossuary Line](https://ossuary.xf1l-labs.si/) in a WebGL 2 browser. Rotate a phone to landscape. Choose **Begin Journey** to start or **Continue** to pick up your existing browser save. Choose **Transmission** for a 36-second film rendered by the game. You can skip it without changing your save.

Watch the passenger train pass on the approach to Cistern. On the platform, look for Rosette's moving gills and the uneven gait of Brine. Each of the seven stops has a short arrival shot. Use **Settings** to switch off the arrival shots or camera effects. The game adjusts 3D resolution as you play. On slower devices, try **Low resolution**.

To run a local copy, extract the [browser build](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/The-Ossuary-Line-Web.zip) into `dist/`, or build it from source below. Serve `dist/` from the repository root.

```sh
python3 -m http.server 8152 --bind 127.0.0.1 --directory dist
```

Open [the local game](http://127.0.0.1:8152/) in a browser with WebGL 2. Opening the HTML as a local file bypasses HTTP and prevents the engine from loading. Headphones help with the quieter cues. Volume, subtitles, look sensitivity and low resolution are available under Settings.

## Saving and continuing

**Continue** on the title screen displays your last location and health. The game saves on this device every second during play, on important actions and when the page loses focus. For a deliberate stop, pause and choose **Save & quit**. Wait for the title screen before closing the tab. If the browser blocks saving, the game warns you before you leave.

Continue restores your position, health, weapons, ammunition, medicine, supplies, draisine, discovered rooms, cases, puzzle and creatures. A moving draisine resumes stopped at the same point. After a death, Continue uses the normal retry checkpoint. Finishing the loop clears the save. Choosing **New journey** asks before replacing it.

Return to the same address in the same browser profile. Saves are local to that site and device. Clearing site data or ending a private browsing session can erase them. A different device, browser or Pages hostname has its own save. The Linux application has a separate profile.

## The run

Your battery is quiet. Switch to coal for about five seconds to cover the next leg, then go quiet again. The Cantor comes down from the rooftops as noise builds. A flat battery leaves you crawling.

The train brakes at every station. Disembark, follow the diamond to a supply case and salvage its fuse. Power the red relay to open the service wing. Follow the diamond through the corridors, operate the terminal and return to the cab. At Furnace, the Kiln Host stands between you and the return journey. Listeners hear your footsteps and the relay. Sneak, or throw a noisy lure across the platform to buy six seconds. Watch the Tide gauge even inside the cab. Driving lowers the Tide.

## Six stops before West Bank

| Station | Initial patrol, including Wardens | What to expect |
|---|---|---|
| Cistern | 2 | Follow the blue pipes into the Pumpworks and restore water pressure. |
| The Mill | 3 | Head through the freight yard to align the linked dials in the Gear Loft. |
| Ossuary | 5, including 1 Warden | Explore the burial galleries on either side of the Registry and locate a burial record. |
| Lazaret | 6, including 1 Warden | Override the airlock, find the night chart and use its changing bed order in Isolation. |
| Glasshouse | 7, including 1 Warden | Dodge pulsing vents and reconnect the Nursery grow lights. |
| Furnace | 8, including 2 Wardens | Vent the hall, balance heat in the Kiln and enter the intake hall. |

Each platform is larger than the last. Ordinary Listeners grow tougher and faster. Wardens tower over them and resist stagger. A raised arm and the **Evade** warning signal an incoming strike. Jump onto freight or sprint to gain distance. Landing and sprinting carry much farther than crouched footsteps.

## Inside the service wings

The platform patrol stops at the UV threshold. Inside, the Fold wait in side rooms or patrol between the recesses and terminal. Listen for a scrape before you round a corner. Crouching muffles the latch on a supply case. A loud shot disturbs a nest once per wing. Use a lure to draw the Fold away from a cache. A solid wall blocks their sight, but they can follow noise around a corner.

**Flashlight** — Press **F** on foot or tap the torch beside the syringe. It comes on when you enter a wing unless you have already chosen its state. The lamp starts with 48 seconds of light. Each filter restores up to 24 seconds. Boarding adds up to 14 seconds. Power carries between stops. The light flickers below eight seconds and switches off at zero.

A Fold recoils after 0.35 seconds in the beam and then pursues you. It takes over eight seconds to become sensitive to light again. Keeping the beam on it wastes charge.

**Watch the wall bodies.** Six bodies line each service wing. The game picks two sleepers per wing at the first two stops, three at the next two and four at the last two. New journeys reshuffle them. Checkpoint retries keep the same selection. A sleeper wakes if you stay within 2.1 m for about 0.17 seconds or hold the beam on it for 0.61 seconds within 14 m. Concrete blocks both triggers. Watch for a red flush and listen for tearing. You have about 1.2 seconds before it peels away and hunts you.

![A host in the Pumpworks](verification/slough.jpg)

**Avoid the roots.** Touching the growth within 1.54 m of a body or its empty web drains 2 HP per second. The loss rises by 1 HP per second after each five seconds of continuous contact. Step clear to reset the rate. Each indoor supply or filter box gives one point of protection for the rest of that station, down to a minimum of 1 HP per tick. Tags and charts tell a story or solve a puzzle and provide no protection.

At later stops, the Fold have more health, hit harder, hear walking from farther away and recover faster from light. You can still sneak past them or use a lure. The HUD warns you when a body tears free and shows the current health cost while you're touching a web.

Fungal shelves spread across the walls while you explore. Opening cases speeds up growth. The Tide still rises slowly as you search. Operating a terminal pauses the Tide, the lamp and the hunters. You have a short grace period after disconnecting. The diamond guides you around corners. The map fills in as you move. The arrow marks the platform, the diamond marks the terminal, **#** marks the night chart and **X** marks the intake hall entrance.

Each stop has three optional finds. The **+** case holds ten rounds, two lures and one scrap. An **F** filter clears 45 percentage points of Tide, adds 26 percentage points of cab charge, restores one coal and tops up your flashlight. Each **T** marks a crew tag with a final message. Collect all six tags in one run to change the ending.

Click or tap the panel controls, or use **1–4**. **R** resets a puzzle. At the Ossuary, use two wheels for the row and one for the drawer. **E** continues after a solution. **Esc** disconnects. You can backtrack for supplies until you board the cab.

## The Kiln Host

Entering the intake hall seals the gate and saves a checkpoint with full health, a full magazine and at least 32 spare rounds. The Kiln Host has three 360 HP phases. The shell closes at each phase boundary and during attacks. Watch for its green eye. Move out of the marked circle before spores erupt. For a pulse, wait for **Jump now** and clear the advancing ring. Each phase gets faster.

An emergency reserve supplies eight rounds after a short delay when both the magazine and reserve fall below two. Retry from the intake hall if you die there. Once the host falls, follow the diamond back through the Kiln and drive the last leg to West Bank.

## On the platform

The knife swings silently, with a wind-up and recovery. Gunfire puts the whole platform on alert. The first shot calls a reinforcement and each loud kill can call another until the reserve runs out. Each station has one more reinforcement available than the last, starting with three.

The pistol starts with six rounds loaded and eighteen in reserve. Each supply case adds six. Single fire has a 2.2 second reload. Burst mode fires two rounds per press. Both can hit independently, with high damage up close and a steep falloff at range. A burst requires a 1.65 second reload before the next pair. Mode changes preserve your total ammunition. The red dot shows the center of the focused view. The animated fungal crown counts as a head hit and deals 2.15 times the body damage.

**The Choir** unlocks when you board after The Mill. Press **3**, cycle with **Q** or tap its icon. Hold fire for automatic shots. A hit resonates into up to three other visible enemies within 2.8 m of the first. The Choir starts with 30 rounds and 30 spare. Each of its five illuminated bars represents six rounds, and the last bar turns amber. Reloading takes 2.62 seconds. Indoor **+** cases add another 30 after the unlock. The pistol keeps its own ammo and mode.

![The Choir in landscape touch mode](verification/choir.jpg)

Your 100 HP is separate from hull integrity. Stay near an open medical case to collect a syringe. Ten are spread across the six stops in groups of two, one, two, one, two and two. Seven give 50 HP and three restore full health. Their order changes with each run. The pouch holds three. A full dose takes priority below 50 HP. At 50 HP or higher, you use a smaller dose first if available. Collection and healing each take two seconds. Heal on foot or in the cab. Repeat the same input to cancel an action without losing supplies.

| Action | Desktop | Landscape touch |
|---|---|---|
| Engage drive, brake, disembark, interact or board | E | Chevrons, stop or hand |
| Toggle coal and battery in the cab | F | Flame or lightning |
| Toggle flashlight on foot | F | Torch with battery percentage |
| Move and look | WASD and mouse | Left stick and right-side drag |
| Sprint | Shift while moving forward | Push the stick forward past the rim |
| Attack | Left click or hold | Tap or hold the large attack icon, drag to turn |
| Focus | Hold right click while left-clicking | Tap to toggle or hold, then use the fire control |
| Single or burst | B | Twin-line icon beside ammunition |
| Knife, pistol or Choir | Q or wheel to cycle, 1 / 2 / 3 to equip | Tap the weapon slot |
| Reload on foot | R | Circular arrow |
| Jump | Space | Leaping figure |
| Toggle crouch | C or Ctrl | Crouching figure |
| Throw a lure | P | Tin can |
| Collect a syringe after scavenging | G | Medical case |
| Use a syringe | H | Syringe |
| Spend one scrap to repair the cab | R in cab | Repair icon |
| Crew ledger | J | Pause, then Crew ledger |
| Pause | Escape or Tab | Pause in the upper right |

Rotate a phone to landscape. Begin Journey requests fullscreen on touch devices. The game still works inside the browser where fullscreen is unavailable. Outside the intake hall, a death offers a retry at the start of the last leg.

## Deploy

Upload the contents of the root `dist/` directory. With an authenticated Wrangler installation, run this from the repository root.

```sh
wrangler pages deploy dist --project-name the-ossuary-line --branch main
```

Both [Pages](https://the-ossuary-line.pages.dev/) and the [custom domain](https://ossuary.xf1l-labs.si/) use the production deployment. Run `python3 ossuary/tools/live_check.py` from the repository root to compare each public asset on the custom domain with its local copy.

Keep the supplied `_headers` file. The single-threaded WebGL 2 build requires no cross-origin isolation. The static loader inflates `engine.bin` as a WASM stream using the browser's gzip decoder, falling back to the bundled fflate decoder. All resources are local. No account, API endpoint or runtime credentials are required by the game.

## Build from source

The game was built with Godot 4.8 stable and its matching Web export templates, Node 24, npm, Bash and Python 3. From this directory run the following.

```sh
npm ci
npm run build
npm run preview
```

The browser shell in `web/` owns pointer lock, touch controls, the cockpit instruments, menus, save storage and the Web Audio mixer. The campaign in `game/` controls rail movement, combat, health, timed actions, AI, progression and checkpoints. The entry point in `browser/browser.gd` extends `linux/src/line_world.gd`. It connects browser input, radio, cutscenes and the ledger to the same world used on Linux.

`tools/web_stage.py` assembles the Godot web project under `.cache/browser/`. It combines the campaign and browser scripts with the shared shaders, Jolt physics, animation, Aftergrowth kit and surface maps in `linux/`. The web build imports those maps at up to 1024 pixels with mipmaps. Make edits in the source directories. Rebuild and use the exported HTML to test the complete interface.

- `art/line.glb` contains 22 Draco-compressed mesh modules. The build decodes this into an intermediate import for Godot, which packs native meshes into `line.pck`. No GLB decoder runs on the phone. To remake the kit, run `tools/forge.py` in a fresh Blender 4 scene with the absolute path of this directory assigned to the Python variable `ROOT`. Then run `node_modules/.bin/gltf-transform draco .cache/foundry.glb art/line.glb --quantize-position 14` and rebuild. The five first-person and medical meshes in `art/props.glb` use `tools/props.py` with the same setup. For this second kit, the input and output paths for Draco are `.cache/props.glb` and `art/props.glb`. The 17 meshes for platforms, enemies and props use the same process with `tools/depths.py`, `.cache/depths.glb` and `art/depths.glb`. The 15 rooms, objects and boss modules in `art/interiors.glb` use `tools/interiors.py` and `.cache/interiors.glb`. The script reads the same maps in `game/plans.gd` used by Godot for collision and routing. Rebuild the interiors after changing those maps. The seven meshes for the Fold, wall casts and fungal colonies use `tools/fungal.py`, `.cache/fungal.glb` and `art/fungal.glb`. The body, empty web and Choir use `tools/revenant.py`, `.cache/revenant.glb` and `art/revenant.glb`.
- `tools/foley.py` synthesizes rain, wind, rail clacks, motor loops, footfalls, static, impacts, lures, mechanical interlocks, attack and medical effects, the Kiln Host’s warning calls and drones with NumPy and SciPy. It also generates the tiling weathering texture with Pillow. FFmpeg encodes the audio. The source includes the finished MP3s. Use `python3 tools/public_audio.py` with a Flite-enabled FFmpeg to regenerate the public radio clips and replacement effects.
- `tools/package.py` integrates the custom shell with the release loader and checks the file cap. `python3 tools/audit.py` checks the shipping files, Draco extensions, texture dimensions, audio decoding and WASM integrity with FFmpeg and ffprobe.
- Run `npm run test:combat` for combat checks and `npm run test:survival` for rail, death and retry checks. These run Godot simulations followed by tests in Chrome. Run `npm test` with Python Playwright, Chrome and hardware WebGL 2 for two complete browser runs. Run `npm run test:depths` for station mechanics, enemy checks and held focus with burst fire on both layouts. Run `npm run test:wings` to verify the six puzzle solutions, room access, one-time loot, the boss checkpoint, both evasions and the crew ending. Run `npm run test:salvage` to visit every optional cache at Cistern on desktop and touch. Run `npm run test:hollows` for the lamp, occlusion, hearing, pursuit, nest and battery checks. Run `npm run test:slough` for wall triggers, damage timing, automatic fire, reload, group hits and two browser contact tests. After publishing, `npm run test:live` compares the public files and starts desktop and touch tests on the custom domain. With the preview running, use `npm run test:save` to check snapshot restoration and restart Chrome with the same profile on desktop and landscape touch. Screenshots are written under `.cache/checks/`.

## Asset notes

The supplied cab illustration frames the moving view. The supplied railway panorama appears on the title screen. The other two concept images guided the architecture and creature design. The 3D kit was built in Blender via Blender MCP. Shaders, vertex colors, WebP textures and additive light sprites provide the surface detail and wet lighting.

The shared [Blender library](linux/atelier/README.md) contributes 47 additional modules. Concrete and rusty iron textures come from Poly Haven. The GitHub edition uses offline Flite speech for Vale, with procedural audio for the Cantor and seven additional effects. See the [art and audio credits](linux/CREDITS.md). Godot, fflate and the three bundled fonts carry their license notices in the shipping directory.
