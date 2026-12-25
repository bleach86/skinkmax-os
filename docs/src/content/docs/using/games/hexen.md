---
title: "Hexen"
game:
  developer: "Raven Software"
  publisher: "id Software"
  released: "30 October 1995, for MS-DOS"
  packages: ["hexen"]
  commands: ["hexen"]
  port:
    name: "Chocolate Hexen"
    url: "https://www.chocolate-doom.org"
    licence: "GPL-2.0 or later"
  comesWith: "the four-level demo, downloaded as it installs"
  screenshot: "../../../../assets/games/hexen.png"
  screenshotAlt: "Hexen on Skink Max: the fighter against an ettin"
---

```
doas apk add hexen
```

Hexen: Beyond Heretic. Its demo can't be shipped in a package, so
installing `hexen` downloads it from
[idgames](https://www.gamers.org/pub/idgames/idstuff/hexen/). If that
failed:

```
doas apk fix hexen-demo
```

For the full game, copy `hexen.wad` into `~/.local/share/games/doom`.
That folder is searched before the demo's.

## Playing

As in [Heretic](/skinkmax-os/using/games/heretic/), with its inventory,
looking and flying keys; `/` jumps. The first pad is set up as Heretic's,
and on a pad with two sticks and four shoulder buttons, A jumps.

## Sound

Its music and sound effects are on the Gravis Ultrasound. As with
Heretic, `-opl3`, `-gus` and `snd_musicdevice` in `hexen.cfg` choose where
the music plays.

## Settings and saved games

In `~/.local/share/chocolate-doom`: `hexen.cfg` and
`chocolate-hexen.cfg`, and the `savegames` folder.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Hexen:_Beyond_Heretic).
