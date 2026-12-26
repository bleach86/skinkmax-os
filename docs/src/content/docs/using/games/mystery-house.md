---
title: "Mystery House"
game:
  developer: "On-Line Systems"
  publisher: "On-Line Systems"
  released: "5 May 1980, for the Apple II; public domain since 1987"
  packages: ["mystery-house"]
  port:
    name: "ScummVM"
    url: "/skinkmax-os/using/games/scummvm/"
  comesWith: "the whole game, downloaded as it installs"
  screenshot: "../../../../assets/games/mystery-house.png"
  screenshotAlt: "Mystery House on Skink Max: the line drawing of the house, from its front yard"
---

## Installing it

```
doas apk add mystery-house
```

This is the Apple II version. It was the first graphical adventure
game, and its pictures are line drawings.

Installing it also downloads the game from
[scummvm.org](https://www.scummvm.org/games/), as its makers allow. If
the download failed, this tries again:

```
doas apk fix mystery-house
```

Start it from its menu entry, or pick it from ScummVM's list of games.

## Playing

You type what to do, as in a text adventure. Each place is drawn
above.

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

More about the game: [Wikipedia](https://en.wikipedia.org/wiki/Mystery_House).
