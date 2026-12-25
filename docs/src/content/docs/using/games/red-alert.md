---
title: "Red Alert"
game:
  developer: "Westwood Studios"
  publisher: "Westwood Studios, Virgin Interactive in Europe"
  released: "22 November 1996, for MS-DOS; freeware in 2008"
  packages: ["vanillara"]
  commands: ["vanillara"]
  port:
    name: "Vanilla Conquer"
    url: "https://github.com/TheAssemblyArmada/Vanilla-Conquer"
    licence: "GPL-3.0 or later"
  comesWith: "nothing: it needs the freeware game files"
  screenshot: "../../../../assets/games/red-alert.png"
  screenshotAlt: "Red Alert on Skink Max: Allied troops attacking a Soviet base in the snow"
---

```
doas apk add vanillara
```

Command & Conquer: Red Alert; `vanillara` is Vanilla Conquer's name for
it. EA made it freeware. Download
`vanilla-conquer-data-installer-ra-freeware.zip` from
[CNCData](https://github.com/OmniBlade/CNCData/releases) on your PC and
unzip it. The `vanillara` folder in it goes in `~/.local/share/games`, so
make that folder on Skink Max:

```
mkdir -p ~/.local/share/games
```

then copy it over the network, from your PC:

```
scp -r vanillara ann@192.168.1.254:.local/share/games/
```

It's about 940 MB, most of it the two discs' movies, so it takes about
an hour; the card's drive hasn't room for it.

It's played as [Command & Conquer](/skinkmax-os/using/games/command-and-conquer/)
is, with the mouse or a pad, its sound on the Gravis Ultrasound.

Settings and saved games are in `~/.config/vanilla-conquer/vanillara`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Command_%26_Conquer:_Red_Alert).
