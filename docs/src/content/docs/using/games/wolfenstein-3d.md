---
title: "Wolfenstein 3D"
game:
  developer: "id Software"
  publisher: "Apogee Software"
  released: "5 May 1992, for MS-DOS"
  packages: ["wolf3d"]
  commands: ["wolf3d"]
  port:
    name: "Intenseflow"
    url: "https://github.com/fabiangreffrath/intenseflow"
    licence: "GPL-2.0 only"
  comesWith: "the shareware episode"
  screenshot: "../../../../assets/games/wolfenstein-3d.png"
  screenshotAlt: "Wolfenstein 3D on Skink Max: a guard on the first floor"
---

```
doas apk add wolf3d
```

For the full game, copy its `.WL6` files into
`~/.local/share/games/wolf3d`; `wolf3d` plays it in place of the
shareware. Spear of Destiny's `.SOD` files go there too; start it with
`wolf3d --game sod`.

Its sound is a PC's with an AdLib and a Sound Blaster: the music and
sound effects on the OPL3, the voices and gunfire on the Gravis
Ultrasound.

Settings and saved games are in `~/.local/share/intenseflow`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Wolfenstein_3D).
