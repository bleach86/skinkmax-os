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

## Installing it

```
doas apk add cavestory
```

The game is freeware, but its data can't be shipped in a package, so
installing it downloads the data from [cavestory.one](https://www.cavestory.one).
If that failed, this tries again:

```
doas apk fix cavestory-data
```

Type `cavestory` to play.

## Playing

| Key | What it does |
| --- | --- |
| <kbd>←</kbd> <kbd>→</kbd> <kbd>↑</kbd> <kbd>↓</kbd> | Move |
| <kbd>Z</kbd> | Jump |
| <kbd>X</kbd> | Fire |
| <kbd>A</kbd> <kbd>S</kbd> | Change weapon |
| <kbd>Q</kbd> | The inventory |
| <kbd>W</kbd> | The map |
| <kbd>Esc</kbd> | The menu |

To play with a pad, first give it its buttons: in the menu, choose
**Options**, then **Controls**.

## Sound

The music plays on the Gravis Ultrasound. The sound effects play on the
Sound Blaster.

## Settings

Settings and saved games are in `~/.local/share/nxengine`.

More about the game: [Wikipedia](https://en.wikipedia.org/wiki/Cave_Story).
