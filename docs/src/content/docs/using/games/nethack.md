---
title: "NetHack"
game:
  developer: "NetHack DevTeam"
  released: "28 July 1987; version 5.0 in May 2026"
  packages: ["nethack"]
  commands: ["nethack"]
  port:
    name: "NetHack 5.0"
    url: "https://www.nethack.org"
    licence: "NetHack General Public License"
  comesWith: "the whole game"
  screenshot: "../../../../assets/games/nethack.png"
  screenshotAlt: "NetHack on Skink Max, in the console: a rogue and her kitten in the first room"
---

## Installing it

```
doas apk add nethack
```

Type `nethack` to play. It plays in a console, or in a terminal on the
desktop: its menu entry opens one.

## Saving

Saved games and the high scores are kept in `~/.local/share/nethack`.
Each player has their own.

## Settings

NetHack's options go in `~/.nethackrc`. The
[Guidebook](https://www.nethack.org/v500/Guidebook.html) describes them.

More about the game: [Wikipedia](https://en.wikipedia.org/wiki/NetHack).
