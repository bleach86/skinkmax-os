---
title: "Mystery House"
game:
  developer: "On-Line Systems"
  publisher: "On-Line Systems"
  released: "5 May 1980, for the Apple II; public domain since 1987"
  packages: ["mystery-house"]
  port:
    name: "ScummVM"
    url: "/skinkmax-os/using/games/scummvm/"
  comesWith: "the whole game, downloaded as it installs"
  screenshot: "../../../../assets/games/mystery-house.png"
  screenshotAlt: "Mystery House on Skink Max: the line drawing of the house, from its front yard"
---

```
doas apk add mystery-house
```

The Apple II version: the first graphical adventure game, its pictures line drawings. Installing it downloads the game from
[scummvm.org](https://www.scummvm.org/games/), as its makers allow; if
that failed, `doas apk fix mystery-house` tries again. It has a menu entry, and
is in ScummVM's list of games.

You type what to do, as in a text adventure, and each place is drawn above. Ctrl+F5 opens ScummVM's menu, to save, load
or quit; see [ScummVM](/skinkmax-os/using/games/scummvm/) for its sound
and where it keeps saved games.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Mystery_House).
