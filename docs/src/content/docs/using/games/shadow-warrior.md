---
title: "Shadow Warrior"
game:
  developer: "3D Realms"
  publisher: "GT Interactive"
  released: "13 May 1997 (shareware), for MS-DOS"
  packages: ["sw"]
  commands: ["sw"]
  port:
    name: "JFShadowWarrior"
    url: "https://github.com/jonof/jfsw"
    licence: "GPL-2.0 or later and the Build licence"
  comesWith: "the shareware episode, downloaded as it installs"
  screenshot: "../../../../assets/games/shadow-warrior.png"
  screenshotAlt: "Shadow Warrior on Skink Max: Lo Wang's sword and two enemies in the city"
---

```
doas apk add sw
```

Its shareware episode can't be shipped in a package, so installing `sw`
downloads it from a mirror of [3D Realms' site](https://www.gamers.org/pub/mirrors/ftp.3drealms.com/share/).
If that failed:

```
doas apk fix sw-shareware
```

For the full game, copy its `SW.GRP` into `~/.jfsw`. That folder is
searched before the shareware's.

## Playing

The arrow keys move, Ctrl fires, Space opens doors, A jumps and Z
crouches; the mouse turns and fires. The first pad works as soon as it's
plugged in: Controller Buttons Setup and Controller Axes Setup in the
options set it up, and Apply Modern Defaults gives it a twin-stick
layout.

## Sound

Its music and sound effects are on the Gravis Ultrasound. `sw -opl3`
plays the music on the OPL3; to keep it there, set `MusicDevice` to `9`
under `[Sound Setup]` in `~/.jfsw/sw.cfg`.

## Settings and saved games

In `~/.jfsw`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Shadow_Warrior_(1997_video_game)).
