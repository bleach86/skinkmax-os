---
title: "Dune II"
game:
  developer: "Westwood Studios"
  publisher: "Virgin Games"
  released: "December 1992, for MS-DOS"
  packages: ["dune2"]
  commands: ["dune2"]
  port:
    name: "OpenDUNE"
    url: "https://github.com/OpenDUNE/OpenDUNE"
    licence: "GPL-2.0 only"
  comesWith: "nothing: it needs your own copy of the game"
  screenshot: "../../../../assets/games/dune-ii.png"
  screenshotAlt: "Dune II on Skink Max: House Atreides' first mission, the construction yard selected"
---

```
doas apk add dune2
```

It needs the files of Dune II version 1.07, the European, American or
Hall of Fame release: its `.PAK` files and `DUNE2.EXE`, as its installer
leaves them (from floppy images, see [Getting the files from floppies or
a CD](/skinkmax-os/using/games/#getting-the-files-from-floppies-or-a-cd)).
They go in `~/.local/share/opendune`, so make that folder on Skink Max:

```
mkdir -p ~/.local/share/opendune
```

then copy them over the network, from the game's folder on your PC:

```
scp *.PAK DUNE2.EXE ann@192.168.1.254:.local/share/opendune/
```

Play it with the mouse, as on the PC. The first time, the introduction
plays to the end; after that, a key or a click skips it.

Its sound is a PC's with a Sound Blaster: the music on the OPL3, as an
AdLib played it, and the speech and sound effects on the Gravis
Ultrasound.

Settings and saved games are in `~/.config/opendune`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Dune_II).
