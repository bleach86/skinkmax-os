---
title: "Abuse"
game:
  developer: "Crack dot Com"
  publisher: "Electronic Arts"
  released: "March 1996, for MS-DOS"
  packages: ["abuse"]
  commands: ["abuse"]
  port:
    name: "Abuse"
    url: "https://github.com/Xenoveritas/abuse"
    licence: "GPL-2.0 or later and public domain"
  comesWith: "the whole game; its sound downloaded as it installs"
  screenshot: "../../../../assets/games/abuse.png"
  screenshotAlt: "Abuse on Skink Max: Nick against flying ants"
---

## Installing it

```
doas apk add abuse
```

Crack dot Com put the game's source code and data in the public domain.
Its sound and music can't be shipped in a package, so installing it
downloads them from [abuse.zoy.org](http://abuse.zoy.org). If that
failed, this tries again:

```
doas apk fix abuse-sfx
```

Type `abuse` to play.

## Playing

Play it with the keyboard and the mouse together.

| Key or mouse | What it does |
| --- | --- |
| <kbd>←</kbd> <kbd>→</kbd> <kbd>↑</kbd> <kbd>↓</kbd>, or <kbd>W</kbd> <kbd>A</kbd> <kbd>S</kbd> <kbd>D</kbd> | Move |
| The mouse | Aim |
| Left button | Fire |
| Right button | Use your special power |
| The wheel | Change weapon |

It plays with a pad too:

| Pad button | What it does |
| --- | --- |
| Left stick or d-pad | Move |
| Right stick | Aim |
| R | Fire |
| L | Use your special power |
| A | Up (jump) |
| B | Down |
| X, Y | Change weapon |
| Start | <kbd>Enter</kbd> |
| Select | <kbd>Esc</kbd> |

The first time it runs, it asks you to pick the darkest grey you can see.

## Sound

The music plays on the Gravis Ultrasound. The sound effects play on the
Sound Blaster.

To play the music on the OPL3 instead, start it with `abuse -opl3`. To
keep it there, set `opl3=1` in `~/.abuse/abuserc`.

## Settings

Settings and saved games are in `~/.abuse`.

More about the game: [Wikipedia](https://en.wikipedia.org/wiki/Abuse_(video_game)).
