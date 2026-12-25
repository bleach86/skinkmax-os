---
title: "Duke Nukem 3D"
game:
  developer: "3D Realms"
  publisher: "FormGen"
  released: "29 January 1996 (shareware), for MS-DOS"
  packages: ["duke3d"]
  commands: ["duke3d"]
  port:
    name: "JFDuke3D"
    url: "https://github.com/jonof/jfduke3d"
    licence: "GPL-2.0 or later and the Build licence"
  comesWith: "the shareware episode"
  screenshot: "../../../../assets/games/duke-nukem-3d.png"
  screenshotAlt: "Duke Nukem 3D on Skink Max: a pig cop, underwater"
---

```
doas apk add duke3d
```

For the full game, copy its `DUKE3D.GRP`, and `DUKE.RTS` if you have
it, into `~/.jfduke3d`. That folder is searched before the shareware's.

## Playing

The arrow keys move, Ctrl fires, Space opens doors, A jumps and Z
crouches; the mouse turns and fires. The first pad works as soon as it's
plugged in: Options, Input Settings, Controller Setup sets its buttons
and sticks, and Use Modern Defaults gives it a twin-stick layout.

## Sound

Its music and sound effects are on the Gravis Ultrasound. `duke3d -opl3`
plays the music on the OPL3; to keep it there, set `MusicDevice` to `9`
under `[Sound Setup]` in `~/.jfduke3d/duke3d.cfg`.

## Settings and saved games

In `~/.jfduke3d`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Duke_Nukem_3D).
