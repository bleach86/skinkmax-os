---
title: "Tyrian"
game:
  developer: "Eclipse Software"
  publisher: "Epic MegaGames"
  released: "1995, for MS-DOS; freeware in 2004"
  packages: ["opentyrian"]
  commands: ["opentyrian"]
  port:
    name: "OpenTyrian"
    url: "https://github.com/opentyrian/opentyrian"
    licence: "GPL-2.0 or later"
  comesWith: "Tyrian 2.1, whole, downloaded as it installs"
  screenshot: "../../../../assets/games/tyrian.png"
  screenshotAlt: "Tyrian on Skink Max: the ship shooting at a wave of walkers over Tyrian's surface"
---

```
doas apk add opentyrian
```

The game is free, but its data can't be shipped in a package, so
installing `opentyrian` downloads it from
[camanis.net](https://camanis.net/tyrian/). If the network was down and
the download failed, the install says so; try again with:

```
doas apk fix tyrian-data
```

In December it asks whether to play its Christmas version;
`opentyrian --no-xmas` skips the question.

Its music is on the OPL3 and its sound effects on the Sound Blaster.

Settings and saved games are in `~/.config/opentyrian`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Tyrian_(video_game)).
