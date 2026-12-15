# Borrowed Air and The Ossuary Line

| Game | Play in your browser | Download for Linux | Source and build guide |
| --- | --- | --- | --- |
| Borrowed Air | [Play Borrowed Air](https://borrowair.xf1l-labs.si/) | [Linux x86-64](https://github.com/abbycantcode/borrowed-air/releases/latest/download/Borrowed-Air-Linux-x86_64.tar.gz) | [Web](dive/README.md) · [Godot](native/README.md) |
| The Ossuary Line | [Play The Ossuary Line](https://ossuary.xf1l-labs.si/) | [Linux x86-64](https://github.com/abbycantcode/borrowed-air/releases/latest/download/The-Ossuary-Line-Linux-x86_64.tar.gz) | [Web and shared campaign](ossuary/README.md) · [Godot](ossuary/linux/README.md) |

[GitHub Releases](https://github.com/abbycantcode/borrowed-air/releases/latest) also has both browser builds and ready-to-open Godot projects.

## Borrowed Air

[Linux edition](native/README.md) · [Play in your browser](https://borrowair.xf1l-labs.si/) · [Field guide](dive/README.md) · [Art and sound credits](dive/ART.md)

Your breathing line fails above Low Quay. You have 60 seconds of air. Behind each lit window, someone is holding on to a pipe and breathing from the pocket of air under the ceiling.

![The rescue sub at Low Quay](borrowed-air/bell-street.jpg)

Repair the air lines in four districts. Each of the 29 households has a reserve. Empty one and the pipe spits out two bubbles worth ten seconds each. You can give the air back. The dive log keeps the name.

## Play on Linux

Extract the Linux download and run `./Borrowed-Air.x86_64`. The standalone Linux edition includes the campaign and a free dive across four expanded districts. The [Linux guide](native/README.md) covers controls, graphics, saves and rebuilding from source.

## First dive

In a browser with WebGL 2, choose **Start dive** and **Enter water**. Headphones help you hear what’s behind you.

**On a phone**, turn it sideways. Steer with the left stick and swipe to look. The rocker changes depth. Hold the crosshair to fire and drag it to aim. The [touch controls](dive/README.md#touch-controls) include a hand that appears near a valve.

**On a keyboard**, swim with WASD. Move the mouse or use the arrow keys to look around. Space takes you up and Q takes you down. The diamond points to the next relay. Hold E by an amber wheel to borrow air. Release at 16 seconds to leave the family its reserve.

Press M to pause and mark a house on the chart. The field manual in the pause menu covers sonar, pulses and decoys. The wildlife journal opens with J.

## Run locally

Use Node.js, npm and a POSIX shell. The following commands build the game and start a local static server with Python 3.

```sh
cd dive
npm ci
npm test
npm run build
python3 -m http.server 8139 --bind 127.0.0.1 --directory ../borrowed-air
```

Open [localhost](http://127.0.0.1:8139/). The build writes a single JavaScript bundle into `borrowed-air/`. That directory contains everything a static host needs. Never serve the repository root.

## Privacy

The game saves progress, sightings and preferences in this browser. Clearing site data erases the save. The game has no accounts, analytics scripts, remote saves or multiplayer service. The hosting provider handles the web requests that deliver the files.

[The development notes](dive/README.md#adding-a-district) explain how to add a district and test a route.
