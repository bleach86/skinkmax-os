---
title: "Jazz Jackrabbit"
game:
  developer: "Epic MegaGames"
  publisher: "Epic MegaGames"
  released: "1 August 1994, for MS-DOS"
  packages: ["openjazz"]
  commands: ["openjazz"]
  port:
    name: "OpenJazz"
    url: "https://github.com/AlisterT/openjazz"
    licence: "GPL-2.0 or later"
  comesWith: "the shareware episode"
  screenshot: "../../../../assets/games/jazz-jackrabbit.png"
  screenshotAlt: "Jazz Jackrabbit on Skink Max: a turtle on Diamondus"
---

```
doas apk add openjazz
```

For the full game, all six episodes, copy the files of your installed
game, the folder with `JAZZ.EXE`, into `~/.local/share/openjazz`. That
folder is searched before the shareware's.

The arrow keys move, Space jumps, Alt fires, Right Ctrl changes weapon,
P pauses and Esc opens the menu. Setup Options in the main menu changes
the keys and the joystick's buttons. During play, F9 shows the frame
rate.

Its music is on the Gravis Ultrasound, and its sound effects are
sampled sound. When another program has the GUS, the music is mixed
with the sound effects instead.

Save Game and Load Game are in the menu that Esc opens during play. A
save takes the character's name, which Setup Options, Character, Name
changes. The DOS game's saves, `SAVE.0` to `SAVE.3`, load too if you
copy them in with the game files.

Settings and saved games are in `~/.config/openjazz`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Jazz_Jackrabbit_(1994_video_game)).
