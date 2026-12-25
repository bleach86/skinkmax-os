---
title: "Cosmo's Cosmic Adventure"
game:
  developer: "Apogee Software"
  publisher: "Apogee Software"
  released: "March 1992, for MS-DOS"
  packages: ["cosmo"]
  commands: ["cosmo"]
  port:
    name: "Cosmo-Engine"
    url: "https://github.com/yuv422/cosmo-engine"
    licence: "GPL-2.0 or later"
  comesWith: "the shareware episode"
  screenshot: "../../../../assets/games/cosmo.png"
  screenshotAlt: "Cosmo's Cosmic Adventure on Skink Max: Cosmo clinging to a vine, saying Ouch!"
---

```
doas apk add cosmo
```

For episodes 2 and 3, copy `COSMO2.STN` and `COSMO2.VOL`, or
`COSMO3.STN` and `COSMO3.VOL`, into `~/.local/share/games/cosmo`, and
start them with `cosmo -ep2` or `cosmo -ep3`.

The arrow keys move, Ctrl jumps and Alt drops a bomb; with a pad, the
d-pad or stick moves, A jumps, B drops a bomb and Start opens the menu.
Esc or F1 opens the menu, to save, load or quit. Cosmo-Engine also binds
keys it uses for testing: during play, the B key adds a bomb, G turns god
mode on or off, W warps to another level and H turns its hack mover on or
off.

Its music is on the OPL3 and its sound effects, the PC speaker's beeps,
on the Gravis Ultrasound. Quitting shows the game's closing text screen.

Settings, high scores and saved games are in
`~/.local/share/cosmo-engine`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Cosmo%27s_Cosmic_Adventure).
