# Release checks

## West Bank · 14 December 2026

[Public game](https://ossuary.xf1l-labs.si/) · [Production deployment](https://46ef80ca.the-ossuary-line.pages.dev/) · [Live file comparison](browser/public-files.txt) · [SHA256SUMS](SHA256SUMS)

The [archive check](archive.txt) matched all 92 files in `ossuary-line-pages.zip` to the export and the local HTTP server. The custom domain returned all 91 public files byte-for-byte. Pages consumes `_headers` as [server configuration](browser/headers.txt). The export totals 32,105,611 bytes. The largest file, `line.pck`, is 18,975,684 bytes. The [asset audit](assets.txt) checked all 58 sound files, WebP sizes, the compressed engine and source models. The running game reported seven sidings and 116 meshes.

### Production browser checks

The [desktop](browser/live-desktop.txt) and [landscape touch](browser/live-mobile.txt) runs on the custom domain used an isolated copy of a [test save](../tools/fixtures/journey-v1.json) recorded on the previous public build. Both restored the same track position, arrived at Cistern, disembarked, fired, reloaded, opened the six-entry ledger and resumed play. A separate [storage test](browser/storage.txt) covered damaged saves, concurrent tabs and blocked storage.

Closing Chrome and reopening the same temporary profile preserved the [desktop](browser/restart-desktop.txt) and [touch](browser/restart-touch.txt) saves. Both runs compared health, inventory, hull, station, loot and sleeper placements. The touch run resumed at [84 HP](browser/public-mobile-continue.jpg). Each run also tested Save & quit and confirmed replacement of the test save.

The [desktop film](browser/film-desktop.txt) ran through its credits and the [touch test](browser/film-touch.txt) used Skip. Both preserved the save exactly and resumed the ride. Chrome ran at 1280 × 720 for desktop and 844 × 390 with touch emulation. These checks did not use a physical phone, gamepad or Safari.

[Passing train](browser/desk-new-siding.jpg) · [Station arrival](browser/desk-new-arrival.jpg) · [Cistern](browser/desk-new-deck.jpg) · [Touch controls](browser/mobile-new-deck.jpg) · [Crew ledger](browser/mobile-crew-ledger.jpg) · [Rosette](browser/desk-rosette.jpg)

The [late-game touch run](browser/chapters-touch.txt) loaded test checkpoints in an isolated profile on the production domain. It solved the [Registry](browser/mobile-registry.jpg), observed the [Kiln Host](browser/mobile-intake-open.jpg) and reached West Bank with [zero](browser/mobile-bank0.jpg) and [six](browser/mobile-bank6.jpg) crew tags.

### Local checks

[Godot simulations](browser/shared.txt) passed 511 checks across eight suites, including the shared world and Linux integration. The [local browser test](browser/chapters-local.txt) restored staged checkpoints for the Registry, the Kiln Host and both West Bank endings. The release checks cover selected points in the campaign. The last uninterrupted full playthrough recorded here is from an earlier release.

To repeat the release checks with Python Playwright and Chrome, run from `ossuary/` after building the game. The scripts use temporary browser profiles.

```sh
python3 tools/live_check.py
python3 tools/web_transfer.py live
python3 tools/web_transfer.py mobile live
python3 tools/film_browser.py live previous
python3 tools/film_browser.py mobile live previous short
python3 tools/journal_browser.py live
python3 tools/journal_browser.py mobile live
mkdir -p .cache/west-bank
FIXTURES="$PWD/.cache/west-bank" godot --headless --path game -s ../tools/registry_fixtures.gd
python3 tools/registry_browser.py mobile live
```

## Earlier releases

These archived recordings and test runs predate the shared Linux and web world.

### Save and Continue

The local [desktop](save-desktop.txt) and [landscape touch](save-mobile.txt) tests closed Chrome and opened the same temporary profile in a new process. Both compared loadouts, health, hull, supplies, syringe order, sleeper assignments and stance. They also tested returning to the menu, resuming and confirming a fresh journey. The same restart tests passed on the production hostname for [desktop](save-live-desktop.txt) and [touch](save-live-mobile.txt). Health and item counts must match exactly. The three continuous cab meters allow a difference below 1e-10 after the JSON round trip. Separate [storage checks](journal-storage.txt) cover blocked storage, a damaged record and two tabs. Mobile screens use Chrome touch emulation. Physical devices and Safari were not tested.

[Desktop title](desk-continue.jpg) · [Touch title](mobile-continue.jpg) · [Restored game](mobile-resumed.jpg) · [Pause menu](mobile-saved.jpg)

### Earlier gameplay checks

The following route and combat captures predate the save feature. In the [desktop live run](live-desktop.txt), the flashlight woke a body, the number of attackers increased and the player backed out of the roots. The first 12 HP hit came from the hunter. In the [touch live run](live-touch.txt), the player boarded after The Mill, entered station three, used [automatic fire while focused](choir-used.jpg) and reloaded. Chrome recorded a Cloudflare Insights script on the public hostname. All game assets and audio are part of the static build.

![The moment a sleeper tears free](peeling.jpg)

### Browser tests

The [full desktop run](desktop.txt) completed all six terminals, all three phases of the Kiln Host and the return to West Bank using keyboard and pointer events in Chrome. The final build includes a minor change to the signal supports, accessible control names and a shorter puzzle prompt after that run.

Separate checks on the final ZIP contents used the game's own save data in clean local browser profiles. Both [desktop](registry-desktop.txt) and [landscape touch](registry-mobile.txt) cleared the [Registry](registry-panel.jpg), restored [Intake Hall](touch-boss.jpg) and reached West Bank with [zero](west-bank.jpg) and [six](crew.jpg) tags. The browser checks used Chrome at 1280 × 720 and emulated touch at 844 × 390. They did not use a physical mobile device.

To repeat the targeted checks, run these commands in `ossuary/` after the web build.

```sh
mkdir -p .cache/west-bank
FIXTURES="$PWD/.cache/west-bank" godot --headless --path game -s ../tools/registry_fixtures.gd
python3 tools/registry_browser.py
python3 tools/registry_browser.py mobile
```

The remaining screenshots and control tests include earlier releases.

### Wall sleepers and Choir

The contact tests on [desktop](web-desktop.txt) and [touch](web-mobile.txt) walk up to the first wall, observe the first HP loss, wait for the five-second increase, then leave the roots. The tests accept both dormant and active outcomes for the first host. The simulation checks both separately.

[Wall body](slough.jpg) · [Touch view](touch-slough.jpg) · [Nursery](touch-nursery.jpg) · [Contact warning](contact.jpg) · [Rising cost](touch-ramp.jpg) · [Choir](choir.jpg) · [Focused view](choir-aim.jpg)

### Hunters and light

The [desktop](hunt-desktop.txt) and [touch](hunt-touch.txt) encounters check quiet approach, startling a Fold, taking damage, distracting it and waking the nest. The [desktop](salvage-desktop.txt) and [touch](salvage-touch.txt) scavenging runs visit all three Pumpworks caches, recharge the lamp, leave the puzzle and solve it on return before [riding to The Mill](outbound.jpg).

[Wall cast](cast.jpg) · [Light off](shadow.jpg) · [Light on](ambush.jpg) · [Touch attack](touch-fold.jpg) · [Nest disturbed](nest.jpg)

### Interiors and puzzles

| Area | Desktop view | Touch puzzle |
| --- | --- | --- |
| Cistern | [Pumpworks](pumpworks.jpg) | [Valves](pumpworks-panel.jpg) |
| The Mill | [Gear Loft](gear-loft.jpg) | [Dial positions](gear-loft-panel.jpg) |
| Ossuary | [Registry](registry.jpg) | [Drawer lock](registry-panel.jpg) |
| Lazaret | [Isolation](isolation.jpg) | [Bed order](isolation-panel.jpg) |
| Glasshouse | [Nursery](nursery.jpg) | [Grow lights](nursery-panel.jpg) |
| Furnace | [Kiln](kiln.jpg) | [Heat transfer](kiln-panel.jpg) |

[Touch map](touch-map.jpg) · [Supply case](case-near.jpg) · [Crew record](record.jpg) · [Closed shell](closed.jpg) · [Open eye](kiln-host.jpg) · [Spore warning](spores.jpg) · [Touch arena](touch-boss.jpg)

### Godot simulations

All 371 checks passed. The [61 save checks](journal.txt) round-trip low resources, inventory, pickups, enemy states, puzzle progress, boss phases, retry and the final leg. The [69 wall and Choir checks](slough.txt) cover randomized assignments, valid spawn points, warning timing, blocked light, first contact, rising damage, cache protection, retries, shot cadence, reload and linked damage. The [58 Fold checks](hollows.txt) cover all six indoor populations, growth, the flashlight battery, checkpoint restoration, occlusion, lure response, the startle cooldown and routing around walls. The [89 interior tests](wings.txt) cover reachability, walls, track visibility, one-time supplies, filters, crew records, incorrect input, puzzle solutions, phase limits, boss retry, movement to avoid attacks and the crew ending. The [38 station tests](depths.txt) cover movement, enemies, overrides and platform hazards. The [37 combat checks](combat.txt) cover patrols, cover, jumping, health and inventory. The [19 survival checks](simulation.txt) cover the track, exposure, power, hearing, relays and retry.

See [build and test instructions](../README.md).

### Control regression tests

The focused control tests below predate the indoor hunters.

| Test | Coverage |
| --- | --- |
| [Desktop combat](fps-desktop.txt) | Weapon switching, knife swings, right and left mouse buttons together, reloading, jumping, ducking, collecting and using medicine |
| [Touch combat](fps-touch.txt) | Icon controls, moving with the left thumb while dragging fire with the right, melee, jumping, ducking and medical actions |
| [Desktop burst](burst-desktop.txt) and [touch burst](burst-touch.txt) | Keep focus held while attacking, two-shot limit, empty check, manual reload, single fire and lure controls |
| [Noisy encounter](encounter.txt) | A loud kill and two arrivals |
| [Exposure and retry](retry.txt) | Fallback gzip decoder, Cantor attack, hull damage, Tide death and retry |

### Browser captures

[Title](title.jpg) · [Cab](cab.jpg) · [Cantor](cantor.jpg) · [Rising Tide](tide.jpg) · [West Bank](west-bank.jpg)

[Cistern](fps.jpg) · [The Mill](mill.jpg) · [Ossuary](platform.jpg) · [Lazaret](lazaret.jpg) · [Glasshouse](glasshouse.jpg) · [Furnace](furnace.jpg)

[Knife](knife.jpg) · [Swing](slash.jpg) · [Red dot](optic.jpg) · [Burst](burst.jpg) · [Encounter](encounter.jpg) · [Reinforcements](reinforcements.jpg) · [Medical case](case.jpg) · [Taking a syringe](collect.jpg) · [Healing](heal.jpg)

![The Warden at Glasshouse](warden.jpg)
