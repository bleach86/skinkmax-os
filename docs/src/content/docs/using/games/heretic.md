---
title: "Heretic"
game:
  developer: "Raven Software"
  publisher: "id Software"
  released: "29 December 1994 (shareware), for MS-DOS"
  packages: ["heretic"]
  commands: ["heretic"]
  port:
    name: "Chocolate Heretic"
    url: "https://www.chocolate-doom.org"
    licence: "GPL-2.0 or later"
  comesWith: "the shareware episode"
  screenshot: "../../../../assets/games/heretic.png"
  screenshotAlt: "Heretic on Skink Max: the ethereal crossbow against golems"
---

```
doas apk add heretic
```

For the full game, copy `heretic.wad` into `~/.local/share/games/doom`.
That folder is searched before the shareware's.

## Playing

As well as [Doom](/skinkmax-os/using/games/doom/)'s keys: `[` and `]` pick
from the inventory and Enter uses it, Page Down, Delete and End look up,
down and ahead, and Page Up, Insert and Home fly up, down and level.

The first pad is set up as in Doom the first time Heretic runs. On a pad
with two sticks and four shoulder buttons, X also uses the artifact
picked, the d-pad's left and right pick from the inventory, and its up
and down fly up and down; pressing the left stick flies level.

The startup screen and the closing text screen, as on DOS, show in the
console as it starts and quits.

![Heretic's closing text screen](../../../../assets/games/heretic-exit.png)

## Sound

Its music and sound effects are on the Gravis Ultrasound. `heretic -opl3`
plays the music on the OPL3; to keep it there, set `snd_musicdevice` to
`3` in `heretic.cfg` (`5` is the Gravis Ultrasound), and `-gus`
overrides that. A settings file from before the Gravis Ultrasound played
the music has `3`.

## Settings and saved games

In `~/.local/share/chocolate-doom`: `heretic.cfg` and
`chocolate-heretic.cfg`, and the `savegames` folder.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Heretic_(video_game)).
