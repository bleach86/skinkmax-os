---
title: "Raptor: Call of the Shadows"
game:
  developer: "Cygnus Studios"
  publisher: "Apogee Software"
  released: "1 April 1994, for MS-DOS"
  packages: ["raptor-cots"]
  commands: ["raptor"]
  port:
    name: "Raptor"
    url: "https://github.com/skynettx/raptor"
    licence: "GPL-2.0 only"
  comesWith: "the shareware episode"
  screenshot: "../../../../assets/games/raptor.png"
  screenshotAlt: "Raptor on Skink Max: a fighter jet against three enemy planes over the sea"
---

```
doas apk add raptor-cots
```

For the full game, copy its `FILE0000.GLB` to `FILE0004.GLB` into
`~/.local/share/Raptor`. That folder is searched before the
shareware's. They must be version 1.2 or later.

## The start screen and setup

Raptor starts with its start screen: Run Raptor, Run Setup or Exit, picked
with the arrow keys and Enter. Run Setup chooses the music card, the
sound effects card and the controls (keyboard, mouse or joystick), and
Controller Config sets the keys and buttons; Save Settings keeps them.
To start the game without the start screen, set `setup_menu` to `0`
under `[Setup]` in `~/.local/share/Raptor/SETUP.INI`.

## Playing

The arrow keys move, Ctrl fires, Alt fires the special weapon, Space
changes it and Right Shift drops a mega bomb. With the joystick chosen in
the setup, the first pad plays it.

Quitting shows the game's closing text screen in the console.

![Raptor's closing text screen in the console](../../../../assets/games/raptor-exit.png)

## Sound

Its music and sound effects are on the Gravis Ultrasound. For the music
on the OPL3, pick Adlib as the music card in the setup; `raptor -opl3`
plays it there just once, and `raptor -gus` on the Gravis Ultrasound.

## Settings and saved games

In `~/.local/share/Raptor`, with `SETUP.INI`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Raptor:_Call_of_the_Shadows).
