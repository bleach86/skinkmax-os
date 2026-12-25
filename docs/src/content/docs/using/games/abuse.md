---
title: "Abuse"
game:
  developer: "Crack dot Com"
  publisher: "Electronic Arts"
  released: "March 1996, for MS-DOS"
  packages: ["abuse"]
  commands: ["abuse"]
  port:
    name: "Abuse"
    url: "https://github.com/Xenoveritas/abuse"
    licence: "GPL-2.0 or later and public domain"
  comesWith: "the whole game; its sound downloaded as it installs"
  screenshot: "../../../../assets/games/abuse.png"
  screenshotAlt: "Abuse on Skink Max: Nick against flying ants"
---

```
doas apk add abuse
```

Crack dot Com put the game's source code and data in the public domain.
Its sound and music can't be shipped in a package, so installing `abuse`
downloads them from [abuse.zoy.org](http://abuse.zoy.org). If that
failed:

```
doas apk fix abuse-sfx
```

Abuse is played with the keyboard and mouse together: the arrow keys or
WASD move, the mouse aims, the left button fires, the right button uses
your special power, and the wheel changes weapons. With a pad: the
left stick or d-pad moves, the right stick aims, R fires, L uses the
special power, A is up (jump), B is down, X and Y change weapons, Start is
Enter and Select is Esc.

The first time it runs, it asks you to pick the darkest grey you can see.

Its music is on the Gravis Ultrasound and its sound effects on the
Sound Blaster. `abuse -opl3` plays the music on the OPL3; to keep it
there, set `opl3=1` in `~/.abuse/abuserc`.

Settings and saved games are in `~/.abuse`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Abuse_(video_game)).
