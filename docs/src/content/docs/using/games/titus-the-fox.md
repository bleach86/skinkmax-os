---
title: "Titus the Fox"
game:
  developer: "Titus France"
  publisher: "Titus France"
  released: "1992"
  packages: ["titus"]
  commands: ["titus"]
  port:
    name: "OpenTitus"
    url: "https://github.com/stople/OpenTitus"
    licence: "GPL-3.0 or later"
  comesWith: "nothing: it needs your own copy of the game"
  screenshot: "../../../../assets/games/titus-the-fox.png"
  screenshotAlt: "Titus the Fox on Skink Max: Titus in the first level's street at night"
---

```
doas apk add titus
```

It needs the PC version of Titus the Fox: To Marrakech and Back, its
`TITUS` folder as its installer leaves it (from floppy images, see
[Getting the files from floppies or a
CD](/skinkmax-os/using/games/#getting-the-files-from-floppies-or-a-cd)).
The folder goes in `~/.local/share/opentitus`, so make that folder on
Skink Max:

```
mkdir -p ~/.local/share/opentitus
```

then copy it over the network, from the folder on your PC that holds
`TITUS`:

```
scp -r TITUS ann@192.168.1.254:.local/share/opentitus/
```

The arrow keys move, Up jumps and Down crouches. Space while crouching
picks up what Titus is next to; Space again throws it, upwards with Up
held. P pauses, E shows his energy and F4 the status page. Esc quits
straight away.

There are no saved games: the lamps in some levels show a code, and
Password in the main menu takes it to start from that level.

Its music and sound effects are on the OPL3, as an AdLib played them. F3
turns the music off and on.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Titus_the_Fox).
