---
title: "ScummVM"
game:
  packages: ["scummvm"]
  commands: ["scummvm"]
  port:
    name: "ScummVM"
    url: "https://www.scummvm.org"
    licence: "GPL-3.0 or later"
---

ScummVM plays the classic point-and-click adventure games. Eleven that
their makers released as freeware are packaged, each on its own:

| Game                                | Package                      |
| ----------------------------------- | ---------------------------- |
| [Beneath a Steel Sky](/skinkmax-os/using/games/beneath-a-steel-sky/) | `beneath-a-steel-sky` |
| [Flight of the Amazon Queen](/skinkmax-os/using/games/flight-of-the-amazon-queen/) | `flight-of-the-amazon-queen` |
| [Lure of the Temptress](/skinkmax-os/using/games/lure-of-the-temptress/) | `lure-of-the-temptress` |
| [Drascula: The Vampire Strikes Back](/skinkmax-os/using/games/drascula/) | `drascula` |
| [DreamWeb](/skinkmax-os/using/games/dreamweb/) | `dreamweb` |
| [Nippon Safes, Inc.](/skinkmax-os/using/games/nippon-safes/) | `nippon-safes` |
| [Sołtys](/skinkmax-os/using/games/soltys/) | `soltys` |
| [Sfinx](/skinkmax-os/using/games/sfinx/) | `sfinx` |
| [God of Thunder](/skinkmax-os/using/games/god-of-thunder/) | `god-of-thunder` |
| [Mystery House](/skinkmax-os/using/games/mystery-house/) | `mystery-house` |

Installing one installs ScummVM too, and downloads the game from
[scummvm.org](https://www.scummvm.org/games/):

```
doas apk add beneath-a-steel-sky
```

Each game has a menu entry, and appears in ScummVM's own list the next
time `scummvm` starts; removing its package takes it off the list. If a
download failed, `doas apk fix` with the game's package tries again.

ScummVM and its games take a while to start; once running, they play at
full speed. Their AdLib music plays on the OPL3, and speech and sound
effects on the Sound Blaster. Ctrl+F5 opens ScummVM's menu in any game,
to save, load or quit.

## Your own games

ScummVM plays many more, from the files of your own copies. Copy a game's
files into a folder of their own, start `scummvm`, click Add Game and pick
that folder. ScummVM's [compatibility list](https://www.scummvm.org/compatibility/)
says which games it plays, and its
[wiki](https://wiki.scummvm.org/index.php/Datafiles) which files each
needs.

Settings are in `~/.config/scummvm`, saved games in
`~/.local/share/scummvm/saves`.
