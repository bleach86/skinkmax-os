---
title: "Cave Story"
game:
  developer: "Studio Pixel (Daisuke Amaya)"
  publisher: "Studio Pixel"
  released: "20 December 2004, for Windows, freeware"
  packages: ["cavestory"]
  commands: ["cavestory"]
  port:
    name: "NXEngine-evo"
    url: "https://github.com/nxengine/nxengine-evo"
    licence: "GPL-3.0 or later"
  comesWith: "the whole game, downloaded as it installs"
  screenshot: "../../../../assets/games/cave-story.png"
  screenshotAlt: "Cave Story on Skink Max: Quote shooting a critter in the First Cave"
---

```
doas apk add cavestory
```

The game is freeware, but its data can't be shipped in a package, so
installing `cavestory` downloads it from
[cavestory.one](https://www.cavestory.one). If that failed:

```
doas apk fix cavestory-data
```

The arrow keys move, Z jumps, X fires, A and S change weapons, Q opens the
inventory, W the map, and Esc the menu. A pad works once you give it its
buttons in the menu's Options, Controls.

Its music is on the Gravis Ultrasound and its sound effects on the Sound
Blaster.

Settings and saved games are in `~/.local/share/nxengine`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Cave_Story).
