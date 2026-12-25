---
title: "Sfinx"
game:
  developer: "LK Avalon"
  publisher: "LK Avalon"
  released: "1997, for MS-DOS; freeware in September 2014, with a new English translation"
  packages: ["sfinx"]
  port:
    name: "ScummVM"
    url: "/skinkmax-os/using/games/scummvm/"
  comesWith: "the whole game, downloaded as it installs"
  screenshot: "../../../../assets/games/sfinx.png"
  screenshotAlt: "Sfinx on Skink Max: the hero at his computer, playing a game"
---

```
doas apk add sfinx
```

The English version. Installing it downloads the game from
[scummvm.org](https://www.scummvm.org/games/), as its makers allow; if
that failed, `doas apk fix sfinx` tries again. It has a menu entry, and
is in ScummVM's list of games.

It's played with the mouse. Ctrl+F5 opens ScummVM's menu, to save, load
or quit; see [ScummVM](/skinkmax-os/using/games/scummvm/) for its sound
and where it keeps saved games.

Release details: [ScummVM's wiki](https://wiki.scummvm.org/index.php/Sfinx) and [ScummVM's announcement](https://www.scummvm.org/news/20140918/).
