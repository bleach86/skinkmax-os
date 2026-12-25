---
title: "Ultima IV"
game:
  developer: "Origin Systems"
  publisher: "Origin Systems"
  released: "16 September 1985, for the Apple II; MS-DOS in October 1987"
  packages: ["xu4"]
  commands: ["xu4"]
  port:
    name: "xu4"
    url: "https://xu4.sourceforge.net"
    licence: "GPL-3.0 or later"
  comesWith: "nothing: it needs your own game files"
  screenshot: "../../../../assets/games/ultima-iv.png"
  screenshotAlt: "Ultima IV on Skink Max: talking to Chuckles the jester at Castle Britannia"
---

```
doas apk add xu4
```

Ultima IV: Quest of the Avatar. It needs the DOS version's files, the
folder with `AVATAR.EXE` in it: GOG gives the game away. Copy that folder
into `~/.local/share/xu4` as `ultima4`, or its zip as `ultima4.zip`.

Its music is the Apple II version's score, its parts to the left and
right as the Apple's two sound chips played them, on the Gravis
Ultrasound; Music Device in the Sound Options menu moves it to the OPL3.
The sound effects are on the Sound Blaster.

Ultima IV is played with the keyboard: the arrow keys move and each
letter is a command (A attacks, T talks, and so on), as in the manual.
With a pad: the d-pad or left stick moves, A is Enter, B is Esc and X is
Space. Pause pauses; Alt+X quits.

Esc at the title screen's menu opens the game browser. There,
U4-Upgrade plays the game with the fan-made VGA upgrade's graphics,
which comes with the package; Ultima-IV goes back to the original's.

Settings and saved games are in `~/.config/xu4`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Ultima_IV:_Quest_of_the_Avatar).
