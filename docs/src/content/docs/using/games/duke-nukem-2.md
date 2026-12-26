---
title: "Duke Nukem II"
game:
  developer: "Apogee Software"
  publisher: "Apogee Software"
  released: "3 December 1993, for MS-DOS"
  packages: ["duke2"]
  commands: ["duke2"]
  port:
    name: "Duke2Reconstructed"
    url: "https://github.com/lethal-guitar/Duke2Reconstructed"
    licence: "GPL-2.0 or later and MIT"
  comesWith: "the shareware episode"
  screenshot: "../../../../assets/games/duke-nukem-2.png"
  screenshotAlt: "Duke Nukem II on Skink Max: Duke firing down a corridor of pipes, an explosion ahead of him"
---

```
doas apk add duke2
```

For the full game, copy its `NUKEM2.CMP` and `FILE_ID.DIZ` into
`~/.local/share/games/duke2`; `duke2` plays it in place of the
shareware.

The arrow keys move, Ctrl jumps and Alt fires; Configure Keyboard in the
options menu changes them. F1 opens the options menu, H the
instructions, F2 saves, F3 restores a saved game, P pauses, and Esc or Q
quits.

To play with a pad, first run Calibrate Joystick in the options menu
(F1); the game ignores the pad until then. After that, the d-pad or left
stick moves, A jumps, B or X fires and Start pauses.

Its music and AdLib sound effects are on the OPL3, its Sound Blaster
sound effects on the Sound Blaster, and its PC speaker beeps on the
Gravis Ultrasound. The options menu turns each kind of sound on or off.

Settings, high scores and saved games are in `~/.local/share/duke2`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Duke_Nukem_II).
