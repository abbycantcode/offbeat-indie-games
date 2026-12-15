# Linux release checks

The x86-64 local review build passed 511 scripted assertions across eight suites. The physics, archive, display and interchange tests were run separately. [Check output](checks.txt) · [Player guide](../PLAY.md)

## Scope

- The shared campaign suites passed 371 assertions. The native suite passed 140, including all six terminals, switching equipment, radio, health, death, the intake hall retry, both endings, four signal drums, six relay indicators, switching input devices, automatic graphics changes and recovery, save integrity, sight lines at all six photo boards, patrol reuse, windups, neck response, reload handoff, linked hits and missed shots. The scripted route sets positions between interactions and applies controlled damage to the boss. It does not measure the difficulty of a full human playthrough.
- The Jolt simulation checked pose handoff, pause, connected joints, settling on the station floor and a moving ejected object. A separate miss ray hit the actual deck with an upward surface normal. [See the result](fall.jpg).
- A second test extracted the portable archive, verified all included files and used X11 keyboard and mouse events in an isolated Xvfb display. It started a journey, drove, saved and quit, restored the same position in a new process, drove to Cistern, disembarked, moved, attacked and quit cleanly. The virtual software renderer warned that it could not change V-Sync. The test ran with dummy audio.
- The editable Godot archive was prepared without the import cache. Its separate project was imported from a clean directory and exercised with the in-engine sequence and its normal shutdown. An earlier eight-frame forced exit bypassed the shutdown routine and reported six retained resources.
- Controller button, stick, trigger, dead zone and disconnect checks used synthesized Godot events. Physical gamepad operation was not tested.
- The review executable rendered Transmission with a real sound mix. The final H.264 and stereo AAC tracks both run 36 seconds. The movie uses the same scenes as the game with scripted camera and character positions.
- The arrival montage uses a scripted run of the Godot project. The camera test exercised all 828 sampled positions, checked that the Tide held still and verified that the previous camera transform returned at the end. The game also tests pause, immediate disembark, controller X and the option to turn off the shots.
- The seven environment snapshots passed binary, mesh and attribute checks. Independent Blender imports found 4,633 painted mesh placements, including 16 rail sections per location. The GLBs include 96 lights. Blender also reopened the 47-module modelling scene. Each of the seven assembled Blender files was reopened and the start, midpoint and end camera poses were compared to the game. The geometry check cast rays through the centre and four corners at every camera sample. The nearest sampled depth was 0.517 m at Glasshouse, above the camera’s 0.022 m clipping distance.

## Performance samples

Godot 4.8 ran the project on the laptop's AMD Radeon Graphics with Mesa 25.2.8 and the OpenGL compatibility renderer, in a private X11 session on Xwayland. V-Sync was disabled. Measurements use the Godot development executable, including rendering time. The measurements are uncapped short runs. Power mode, background activity and sustained thermals can change the result.

| Scenario | Output | Graphics | Average FPS | Median frame | 95th percentile |
|---|---|---|---:|---:|---:|
| Viaduct | 1280 × 720 | High | 86.8 | 11.3 ms | 13.6 ms |
| Cistern | 1280 × 720 | High | 80.2 | 12.4 ms | 13.0 ms |
| Cistern | 1280 × 720 | Balanced | 101.8 | 9.5 ms | 12.3 ms |
| Cistern | 1280 × 720 | Performance | 159.5 | 6.3 ms | 7.0 ms |
| Furnace | 1280 × 720 | Balanced | 102.1 | 9.8 ms | 10.3 ms |
| Kiln | 1280 × 720 | Balanced | 111.2 | 8.9 ms | 10.0 ms |
| Furnace fight | 1280 × 720 | High | 70.5 | 14.0 ms | 16.1 ms |
| Furnace fight | 1280 × 720 | Auto | 83.4 | 11.7 ms | 14.2 ms |
| Furnace fight | 1920 × 1200 | Auto | 73.4 | 13.6 ms | 15.4 ms |

The benchmark discards 20 warm-up frames, then samples 120 frames per location or 130 on the viaduct. The moving combat scenario starts with eight patrols, two of them Wardens. The camera pans as the player moves laterally. The test keeps the health and ammunition supply high so the same encounter can run repeatedly. The simulation advances at a fixed step. The Auto controller receives the measured intervals between rendered frames.

The 720p combat passes each sampled 300 frames and fired 40 times including warm-up. The panel-size test sampled 560 frames and fired 73 times. Four articulated bodies were still active at the end of each test. Auto finished at 100% 3D scale for 720p and 75% on the larger output. The interface was drawn separately. The hardware test used the panel dimensions in a private display, with no change to the user's desktop.

The earlier baseline at 720p on High averaged 78.7 FPS on the viaduct and 74.7 FPS at Cistern. These samples vary between runs, so the difference is not a controlled speedup estimate.

## Reproduce

From `ossuary/linux`, use `./build.sh` for import, automated tests and Linux export. Run `./package.sh` to make and recheck the archive. Use `./smoke.sh` with Xvfb, xauth, xdotool, jq and Mesa for the separate two-process test. It extracts the game in a temporary directory and isolates the test profile.

With an active graphics session, run `./physics.sh`, `./photo.sh` `./rate.sh` and `./panel.sh` individually. Use a display capable of 1920 × 1200 for the panel test. Run `./atelier/export.sh` for the seven Blender files. Use `./trailer.sh` with FFmpeg and ffprobe for the in-engine movie. Use `./tools/reel_checks.sh` for three repeated end-of-movie audio shutdown checks. Use `./arrivals.sh` for the seven stop camera test or `./arrivals.sh --movie` to capture it. The physics test writes its diagnostics under `logs/`. The screenshot script captures staged gameplay and menus. Use `sha256sum -c SHA256SUMS` from this verification directory to check this release.

## Captures

[Relief train](relief.jpg) · [Water wagon](siding.jpg) · [Roll call](names.jpg) · [Rosette](rosette.jpg) · [Brine](brine.jpg) · [Charge change](charge.jpg) · [Linked hit](current.jpg) · [Surface impact](scorch.jpg)

[Title](title.jpg) · [Cab](cab.jpg) · [Viaduct](rail.jpg) · [Field manual](manual.jpg) · [Controller](controller.jpg) · [Interlock](panel.jpg)

[Cistern](cistern.jpg) · [The Mill](the-mill.jpg) · [Ossuary](ossuary.jpg) · [Lazaret](lazaret.jpg) · [Glasshouse](glasshouse.jpg) · [Furnace](furnace.jpg)

[Listener](receiver.jpg) · [Warden](warden.jpg) · [Pumpworks](pumpworks.jpg) · [Intake Hall](intake.jpg) · [Registry](registry.jpg) · [Water cart](ward-cart.jpg) · [West Bank](west-bank.jpg)
