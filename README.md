# Offbeat Indie Games

Two first-person indie games for the browser and Linux. Play online, download a build, or open either project in Godot.

| Game | Play online | Browser download | Linux x86-64 | Editable project |
| --- | --- | --- | --- | --- |
| Borrowed Air | [Play](https://borrowair.xf1l-labs.si/) | [Web ZIP](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/Borrowed-Air-Web.zip) | [Linux archive](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/Borrowed-Air-Linux-x86_64.tar.gz) | [Godot ZIP](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/Borrowed-Air-Godot.zip) |
| The Ossuary Line | [Play](https://ossuary.xf1l-labs.si/) | [Web ZIP](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/The-Ossuary-Line-Web.zip) | [Linux archive](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/The-Ossuary-Line-Linux-x86_64.tar.gz) | [Godot ZIP](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/The-Ossuary-Line-Godot.zip) |

[All downloads and SHA-256 checksums](https://github.com/abbycantcode/offbeat-indie-games/releases/latest)

## Borrowed Air

Your breathing line fails above Low Quay. You have 60 seconds of air. Repair the relays across four flooded districts. You can borrow air from 29 households, but draining a reserve leaves the family without air. The dive log keeps their names.

![The rescue sub at Low Quay](borrowed-air/bell-street.jpg)

Choose **Start dive**, then **Enter water**. Swim with **WASD**, rise with **Space**, sink with **Q**, and hold **E** at an amber valve to borrow air. **X** gives air back. On a phone, rotate to landscape for the dive controls. The Linux edition adds free dives in four expanded districts, with unlimited air and peaceful wildlife.

[Web controls and source guide](dive/README.md) · [Linux controls and Godot build guide](native/README.md) · [Art and sound credits](dive/ART.md)

## The Ossuary Line

West Bank has lost power. Drive the last train around a 1,344 m loop, restore six elevated stations, and get back before the Mycelial Tide takes your cab. Coal gets you moving fast but draws the Cantor. On foot, use noise to lure creatures away from the service wings.

![Arriving at the overgrown platform at Cistern](ossuary/verification/browser/desk-new-deck.jpg)

Choose **Begin Journey**. Press **E** to drive, brake, disembark, or use a relay. Press **F** to switch power in the cab or toggle the flashlight on foot. The Linux edition includes controller support. The browser edition supports landscape touch controls. **Transmission** plays a short in-engine film from the title screen.

[Campaign, controls, and web build guide](ossuary/README.md) · [Linux controls and Godot build guide](ossuary/linux/README.md) · [Art and audio credits](ossuary/linux/CREDITS.md)

[Blender models and station scenes](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/The-Ossuary-Line-Blender.zip) · [Unreal environment scenes](https://github.com/abbycantcode/offbeat-indie-games/releases/latest/download/The-Ossuary-Line-Unreal-Scenes.zip)

## Run or edit locally

- **Linux** — Extract the archive and run the included executable. Borrowed Air requires a Vulkan driver.
- **Browser** — Extract the Web ZIP into its own folder, run `python3 -m http.server 8000 --bind 127.0.0.1` there, then open [localhost:8000](http://127.0.0.1:8000/) in a WebGL 2 browser.
- **Godot** — Extract the Godot ZIP, import its `project.godot` in Godot 4.8, and press **F5**. The editor snapshots use separate save profiles.

| Game | Browser source | Native source |
| --- | --- | --- |
| Borrowed Air | [Game and build scripts](dive/) · [Static site](borrowed-air/) | [Godot project and asset generators](native/) |
| The Ossuary Line | [Browser shell](ossuary/web/) · [Godot campaign](ossuary/game/) | [Godot desktop source and build scripts](ossuary/linux/) |
