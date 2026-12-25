---
title: "Command & Conquer"
game:
  developer: "Westwood Studios"
  publisher: "Westwood Studios, Virgin Interactive in Europe"
  released: "26 September 1995, for MS-DOS; freeware in 2007"
  packages: ["vanillatd"]
  commands: ["vanillatd"]
  port:
    name: "Vanilla Conquer"
    url: "https://github.com/TheAssemblyArmada/Vanilla-Conquer"
    licence: "GPL-3.0 or later"
  comesWith: "nothing: it needs the freeware game files"
  screenshot: "../../../../assets/games/command-and-conquer.png"
  screenshotAlt: "Command & Conquer on Skink Max: GDI's first mission, on the beach"
---

```
doas apk add vanillatd
```

Command & Conquer, Tiberian Dawn; `vanillatd` is Vanilla Conquer's name
for it. EA made it freeware. Download
`vanilla-conquer-data-installer-td-freeware.zip` from
[CNCData](https://github.com/OmniBlade/CNCData/releases) on your PC and
unzip it. The `vanillatd` folder in it goes in `~/.local/share/games`, so
make that folder on Skink Max:

```
mkdir -p ~/.local/share/games
```

then copy it over the network, from your PC:

```
scp -r vanillatd ann@192.168.1.254:.local/share/games/
```

It's about 940 MB, most of it the two discs' movies, so it takes about
an hour; the card's drive hasn't room for it.

Play it with the mouse, as on the PC. With a pad: the left stick or the
d-pad moves the pointer and the right stick scrolls the map; A clicks,
B right-clicks, X and Y are the G and F keys, LB is Ctrl and RB is Alt,
Back is Esc and Start is Enter. Exit Game in the main menu quits.

Its music, sound and speech are on the Gravis Ultrasound. Missions run
at their full speed at the default game speed, and the movies at their
full 15 frames a second.

Settings and saved games are in `~/.config/vanilla-conquer/vanillatd`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Command_%26_Conquer_(1995_video_game)).
