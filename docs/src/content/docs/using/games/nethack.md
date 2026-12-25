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

```
doas apk add nethack
```

NetHack plays in a console, or in a terminal on the desktop (its menu
entry opens one). Its options go in `~/.nethackrc`, as the
[Guidebook](https://www.nethack.org/v500/Guidebook.html) describes.

Saved games and the high scores are in `~/.local/share/nethack`, each
player's own.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/NetHack).
