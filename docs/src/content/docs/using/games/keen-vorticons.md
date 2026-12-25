---
title: "Commander Keen 1, 2 and 3"
game:
  developer: "Ideas from the Deep"
  publisher: "Apogee Software"
  released: "14 December 1990, for MS-DOS"
  packages: ["keen1", "keen2", "keen3"]
  commands: ["keen1", "keen2", "keen3"]
  port:
    name: "Chocolate Keen"
    url: "https://github.com/jamesfmackenzie/chocolatekeen"
    licence: "GPL-2.0 or later"
  comesWith: "Keen 1 whole; 2 and 3 need your own game files"
  screenshot: "../../../../assets/games/keen-vorticons.png"
  screenshotAlt: "Commander Keen 1 on Skink Max: Keen on a stack of cans, a Yorp beside him"
---

```
doas apk add keen1 keen2 keen3
```

Commander Keen in Invasion of the Vorticons: Marooned on Mars (`keen1`),
The Earth Explodes (`keen2`) and Keen Must Die! (`keen3`). Keen 1 comes
whole. For Keen 2 or 3, copy `KEEN2.EXE` and the `.CK2` files, or
`KEEN3.EXE` and the `.CK3` files, into `~/.local/share/games/keen2` or
`keen3`. They must be version 1.31, as in GOG's and Steam's Commander
Keen Complete Pack.

The arrow keys move, Ctrl jumps, Alt pogoes and both together fire;
Enter picks from the menus and Esc asks whether to quit. F1 shows the
help, F2 turns the sound on or off, F3 changes the keys and F5 saves
the game.

Its sound is the PC speaker's beeps, played on the Gravis Ultrasound.

Settings and saved games are in `~/.local/share/chocolate-keen`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Commander_Keen_in_Invasion_of_the_Vorticons).
