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

## Installing it

```
doas apk add opentyrian
```

The game is free, but its data can't be shipped in a package. Installing
`opentyrian` downloads it from [camanis.net](https://camanis.net/tyrian/).
If the network was down and the download failed, the install says so.
This tries again:

```
doas apk fix tyrian-data
```

Type `opentyrian` to play.

## Playing

In December it asks whether to play its Christmas version. To skip the
question, start it with `opentyrian --no-xmas`.

## Sound

The music plays on the OPL3 and the sound effects on the Sound Blaster.

## Settings

Settings and saved games are kept in `~/.config/opentyrian`.

More about the game: [Wikipedia](https://en.wikipedia.org/wiki/Tyrian_(video_game)).
