---
title: "Commander Keen 4 and 5"
game:
  developer: "id Software"
  publisher: "Apogee Software"
  released: "15 December 1991, for MS-DOS"
  packages: ["keen4", "keen5"]
  commands: ["keen4", "keen5"]
  port:
    name: "Omnispeak"
    url: "https://github.com/sulix/omnispeak"
    licence: "GPL-2.0 or later"
  comesWith: "Keen 4's shareware episode; 5 needs your own game files"
  screenshot: "../../../../assets/games/keen-galaxy.png"
  screenshotAlt: "Commander Keen 4 on Skink Max: Keen in Border Village, a Poison Slug beside him"
---

```
doas apk add keen4 keen5
```

Commander Keen in Goodbye, Galaxy!: Secret of the Oracle (`keen4`) and
The Armageddon Machine (`keen5`). Keen 4 comes with its shareware
episode. For a full game, copy its `GAMEMAPS`, `EGAGRAPH` and `AUDIO`
files (`.CK4` or `.CK5`) into `~/.local/share/games/keen4` or `keen5`.
They must be version 1.4, the EGA version, as in GOG's and Steam's
Commander Keen Complete Pack; other versions crash.

The arrow keys move, Ctrl jumps, Alt pogoes, Space fires and Enter
shows the status screen; F5 and F9 save and load quickly. With a pad:
the d-pad or left stick moves, A jumps, B pogoes, X fires, Back shows
the status screen and Y opens the menu. Keys and buttons can be
changed in the menu's Configure.

Its music and sound effects are on the OPL3, as with an AdLib; if you
pick the PC speaker for the effects, they play on the Gravis
Ultrasound.

Settings and saved games are in `~/.local/share/omnispeak`.

[Commander Keen 6](/skinkmax-os/using/games/keen-6/) is played the same
way.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Commander_Keen_in_Goodbye,_Galaxy).
