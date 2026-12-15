# Field guide

[Play Borrowed Air](https://borrowair.xf1l-labs.si/) · [Build instructions](../README.md#run-locally) · [Credits](ART.md)

## Navigation

The chart pauses the simulation. Choose an amber home to pin its wheel or the white cross to pin a recorder. The mint diamond normally leads to the next job. Swim within a few metres until a prompt appears. You can work a coupling from any angle. Rotating the view, rising and sinking let you take a route above the rooftops. The suit has a pressure ceiling.

| Control | Action |
| --- | --- |
| Move mouse / arrow keys | Look freely. Tap an arrow for a small correction or hold to keep turning |
| W A S D | Swim relative to your view |
| Space / Q | Rise / sink |
| Shift / C | Hold for a noisy burst / quiet swimming with dim suit lights |
| E | Hold to borrow air, recover a tape, operate equipment or leave the district |
| E at pressure valves | Tap once on each of two passes through green |
| X | Hold to give a home air back |
| Left click / F | Fire a visor pulse. Hold to repeat |
| R | Sonar reveals hunters for 5 seconds and gives away your position |
| V | Spend 8 seconds of air to distract nearby hunters with bubbles |
| 1, 2, 3 | Play low, middle, high notes at the pipe organ |
| M | Open or close the district chart |
| J | Open or close the wildlife journal. Use left and right arrows to turn pages |
| P / Escape | Pause |

Mouse look starts when you enter the water. No button needs to be held. If the browser leaves the cursor visible, move it to an edge to keep turning. Auto resolution adapts to frame time. Choose a fixed percentage in Settings if you prefer a constant image size. Turn off camera sway to reduce movement in the view.

Cruise at about 6.35 m/s. Burst reaches 10.8 m/s and burns through air quickly. Silent swimming at 3.25 m/s helps you slip past hunters. The suit glides briefly when you stop kicking. Stop swimming as you reach a coupling to brake. Hold E or the hand icon to stay steady against the current.

### Touch controls

Turn your phone sideways for more room. Turning it upright during a dive pauses the game and stops the oxygen clock. You can resume in either orientation.

- Steer with the left stick. Swipe across open water to look. Hold either end of the rocker to rise or sink, or slide between them.
- Tap the crosshair to fire. Hold to repeat and drag to aim. Each lit arc is one charge.
- Tap the double chevron for burst speed or the crossed speaker to swim silently. Tap again to switch off. Choosing one cancels the other. Pausing clears both.
- Tap the radio waves for sonar or the bubbles to release a decoy. Numbers count down until each is ready again.
- At a coupling, hold the hand to work or borrow. At a pressure valve, tap the hand on two separate passes through green. Hold the curved arrow to return air to a home.
- Use the folded map to pin a destination. The pause menu includes the wildlife journal and an illustrated field manual.

### Hunters and wildlife

The red arc points toward a pursuing hunter. When the reticle turns coral, it shows the threat and how many hits remain. A Stinger or Raker takes one pulse. A Lantern maw needs two. The beam reaches 38 metres and cannot pass through buildings. It has two charges, with 4.5 seconds to recover each one. A miss still draws attention. More hunters wake up as you complete jobs.

Look above the wires for humpbacks and manta rays. Look near the windows for hawksbill turtles, among the cables for glass squid and around the reef for octopuses and crabs. Reef sharks, butterflyfish and ribbon eels complete the nine species you can record. The beam leaves them unharmed.

Hold a harmless animal in the reticle for just under a second from within 29 metres. A hunter in your sights or a nearby interaction takes priority. Record **three different species in one dive** to repair one damaged suit seal and recharge both pulses once. The journal pauses the dive and lets you rotate each 3D animal by dragging it. Your sightings persist in this browser. The three-species challenge starts fresh each dive.

### Survival

Your tank holds 90 seconds. Swimming uses air faster than drifting. Each home starts with 44 seconds. Watch the water rise as you draw air. At 16 seconds the valve closes and someone knocks twice. Let go and hold again to take their reserve.

Emptying a home calls nearby hunters. The first time you do it, two large gold-rimmed bubbles escape on opposite sides of the valve. Swim through them within 45 seconds. Each gives **10 seconds of air** and stays in the water until there's room for all ten in your tank or it expires. Small bubbles and decoys give no air.

Restore at least 16 seconds before leaving the district to save a household. The dive log records every resident you drained, even those you helped afterwards. Draining the same home twice earns no more bubbles. At the end of each dive, the number of names on the list determines your title. The list resets on retry or when you enter a new district.

A sting costs 7 seconds and one suit seal. A bite costs 13 seconds and one seal. Lose all three seals or run out of air and you restart the district. The optional recorder in each district can patch one damaged seal once per crossing. The noise of playing it attracts hunters. Its text is saved in the district briefing.

### Districts

The game has four separately loaded 200 × 200 metre districts. The depth is measured to each district's nominal seabed.

| District | Depth | Homes | Crossing |
| --- | ---: | ---: | --- |
| Low Quay | 32 m | 6 | Bridge two relays and board the rescue sub while Rakers patrol the street. |
| The Cable Gardens | 53 m | 7 | Match three pressure valves and open the nursery manifold. Watch for jellyfish in the current. |
| Saint Orra | 71 m | 8 | Follow the suspended rose windows, collect three notes and replay the call on the pipe organ while Lantern maws hunt by light and sound. |
| The Black Siphon | 96 m | 8 | Isolate the bypasses and fit the seal at the turbine within 52 seconds of lifting it. Swim around the turning intakes to start the freight lift. |

Each successful return unlocks the next district. The game saves unlocks, tapes, settings and your best household count per district in the current browser. A live crossing has no mid-dive save. Replay earlier districts to improve the total, then finish the last district again to see the ending for your new total. Saves are local to the browser and site.

## Hosting

Build from the [repository root](../README.md#run-locally). Deploy only the contents of `borrowed-air/`, including the [response headers](../borrowed-air/_headers). The host must serve `index.html` at the site root. The [Cloudflare Pages guide](https://developers.cloudflare.com/pages/configuration/headers/) explains how Pages applies those headers. A plain local file server ignores them.

The custom domain allows a fixed set of public paths. Keep the original filenames `bell.svg`, `bell-street.webp` and `bell-street.jpg` for the diver mask, Low Quay background and share image. Bump the version query in the HTML, CSS and menu when replacing them. A new path requires updating the domain’s asset rules before release.

## Adding a district

1. Append an entry in [districts.js](src/districts.js). Keep the existing order so saved district numbers remain valid. Choose a unique seed, water colour, visibility, light, depth, optional current, spawn, station position, accent colour and result title. Coordinates are metres east, up from the seabed and south. Horizontal bounds are −100 to 100. The suit can rise to 24.5 m above the nominal floor.
2. Place home valves, hunters, a jellyfish count and optional recorder. Each hunter takes `[x, y, z, patrol radius, completed jobs before waking]`. Omit the last value to start it awake. Each home takes `[x, y, z, flat number, resident name]` and extends north of its coupling. Keep the south approach clear and allow five metres on each side for the bubbles. Check for overlapping footprints, including the station footprint.
3. Add ordered jobs. Relay, valve, tone, seal and pump stations have existing behaviours in [sim.js](src/sim.js). Finish with an exit at the station, or a code after three tone jobs. Keep a seal and its pump in the same crossing. New task types also need prompts in [visor.js](src/visor.js).
4. Add the station mesh and collision dimensions to [stations.js](src/stations.js). Set up district scenery and collision bounds in [city.js](src/city.js), [landmarks.js](src/landmarks.js), [reef.js](src/reef.js) and [patina.js](src/patina.js). Indices above one use light-sensitive hunters. Check [life.js](src/life.js) and [sim.js](src/sim.js) together when changing predator behaviour.
5. Match animal names in [creatures.js](src/creatures.js) and [journal.js](src/journal.js). Keep journal hazards after the harmless entries and update the species count in the journal and the menu. [resonance.js](src/resonance.js) handles observation, targeting and damage. [equipment.js](src/equipment.js) draws the visor pulse.
6. Add a route in [test.mjs](test.mjs). A string goes to a home, a number visits a job, and an array is a waypoint. The route tests swim from spawn using the normal physics, oxygen, obstacles, predators and mission interactions. Each must finish with every household at or above reserve. Test an actual playthrough as well. The automated diver can turn and aim instantly, so these paths check feasibility only.
