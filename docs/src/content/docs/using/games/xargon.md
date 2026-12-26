---
title: "Xargon"
game:
  developer: "Epic MegaGames"
  publisher: "Epic MegaGames"
  released: "1994, for MS-DOS; freeware in 2008"
  packages: ["xargon"]
  commands: ["xargon1", "xargon2", "xargon3"]
  port:
    name: "the game's own source code"
    url: "https://github.com/Malvineous/xargon"
    licence: "GPL-3.0"
  comesWith: "the whole game"
  screenshot: "../../../../assets/games/xargon.png"
  screenshotAlt: "Xargon on Skink Max: Malvineous beside the temple ruins, a beast on the roof"
---

## Installing it

```
doas apk add xargon
```

It comes whole. Each of its three volumes has its own command:

| Volume | Command |
| --- | --- |
| Beyond Reality | `xargon1` |
| The Secret Chamber | `xargon2` |
| Xargon's Fury | `xargon3` |

## Playing

| Key | What it does |
| --- | --- |
| <kbd>←</kbd> <kbd>→</kbd> <kbd>↑</kbd> <kbd>↓</kbd> | Move and climb |
| <kbd>Ctrl</kbd> or <kbd>Alt</kbd> | Jump |
| <kbd>Shift</kbd> | Fire |
| <kbd>Enter</kbd> | Show the inventory |
| <kbd>F1</kbd> | Help |
| <kbd>P</kbd> | Pause |
| <kbd>Esc</kbd> | The menu, to save, load or quit |

| Pad | What it does |
| --- | --- |
| D-pad or stick | Move |
| A | Jump |
| B or X | Fire |
| Y or Select | Show the inventory |
| Start | The menu |

## Saving

Press <kbd>Esc</kbd> and save or load from the menu.

## Sound

The music plays on the OPL3 and the sound effects on the Gravis
Ultrasound.

## Settings

Settings and saved games are kept in `~/.local/share/xargon`.

More about the game: [Wikipedia](https://en.wikipedia.org/wiki/Xargon).
