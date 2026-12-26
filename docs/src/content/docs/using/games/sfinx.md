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

## Installing it

```
doas apk add sfinx
```

This is the English version.

Installing it also downloads the game from
[scummvm.org](https://www.scummvm.org/games/), as its makers allow. If
the download failed, this tries again:

```
doas apk fix sfinx
```

Start it from its menu entry, or pick it from ScummVM's list of games.

## Playing

It's played with the mouse.

| Key | What it does |
| --- | --- |
| <kbd>Ctrl</kbd>+<kbd>F5</kbd> | ScummVM's menu, to save, load or quit |

## Saving

Press <kbd>Ctrl</kbd>+<kbd>F5</kbd> to save or load. Saved games are
kept where ScummVM keeps them: see
[ScummVM](/skinkmax-os/using/games/scummvm/#settings-and-saved-games).

## Sound

The sound plays as in every ScummVM game: see
[ScummVM](/skinkmax-os/using/games/scummvm/#sound).

More about the game: [ScummVM's wiki](https://wiki.scummvm.org/index.php/Sfinx) and
[ScummVM's announcement](https://www.scummvm.org/news/20140918/).
