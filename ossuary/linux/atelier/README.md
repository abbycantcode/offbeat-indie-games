# The Ossuary Line in Blender

Open [Aftergrowth.blend](Aftergrowth.blend) for the 47 modules in eleven collections. Objects in this file sit on a common floor for modelling. Their intended origins are preserved in mesh space. The campaign places its own instances from the exported kit.

The last four collections contain the passenger car, its trestle and flock, the missing-person board, the water tower and cargo crane, the tanker, two alternate crowns, articulated fingers, and the offhand and charge used in first person. The two moving halves of the orange crown share one sculpt called `Bladder`. The game mirrors it around separate pivots.

Each station below has a 30 fps camera move. Open a file and press Space in the timeline to see the framing. Use the active camera view with solid vertex colour shading. For the final rain, fog, creature movement, mechanical signal changes, audio, character animation and motion graphics, see the native game. These files preserve the assembled static geometry, lights, vertex colours and moving camera.

| Station | First subject | Frames |
|---|---|---:|
| [Cistern](Stations/Station01_Cistern.blend) | Rain collection basin | 114 |
| [The Mill](Stations/Station02_TheMill.blend) | Hanging work coats | 114 |
| [Ossuary](Stations/Station03_Ossuary.blend) | Memorial drawers | 114 |
| [Lazaret](Stations/Station04_Lazaret.blend) | Water cart | 114 |
| [Glasshouse](Stations/Station05_Glasshouse.blend) | Peach tree | 114 |
| [Furnace](Stations/Station06_Furnace.blend) | Porcelain relays | 114 |
| [West Bank](Stations/Station07_WestBank.blend) | West Bank signal gantry | 144 |

These files can be regenerated from the original project. Save edits in a separate copy. The camera source is `ossuary/linux/src/arrival.gd`. Run `./atelier/export.sh` from `ossuary/linux` to sample the paths into `logs/SourceArt/Arrivals.json`, rebuild the seven scenes and check the camera keys with Blender.
