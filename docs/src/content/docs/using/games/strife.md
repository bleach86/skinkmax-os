---
title: "Strife"
game:
  developer: "Rogue Entertainment"
  publisher: "Velocity (North America), Studio 3DO (Europe)"
  released: "3 May 1996, for MS-DOS"
  packages: ["strife"]
  commands: ["strife"]
  port:
    name: "Chocolate Strife"
    url: "https://www.chocolate-doom.org"
    licence: "GPL-2.0 or later"
  comesWith: "nothing: it needs your own game files"
  screenshot: "../../../../assets/games/strife.png"
  screenshotAlt: "Strife on Skink Max: an Acolyte of the Order"
---

```
doas apk add strife
```

Strife needs the full game's `strife1.wad` and `voices.wad` (its spoken
dialogue): Strife: Veteran Edition, sold on Steam and GOG, has both in
its folder. Copy them into `~/.local/share/games/doom`. Its shareware
demo isn't a version Chocolate Strife plays.

## Playing

As well as [Doom](/skinkmax-os/using/games/doom/)'s keys: A jumps, Page
Up and Page Down look up and down, Insert and Delete pick from the
inventory, Enter uses it and Backspace drops it, H uses a health item, W
shows your mission and K your keys.

The first pad is set up as in Doom the first time Strife runs; on a pad
with two sticks and four shoulder buttons, A jumps.

The startup screen and the closing text screen, as on DOS, show in the
console as it starts and quits.

## Sound

Its music and sound effects are on the Gravis Ultrasound. As with
[Heretic](/skinkmax-os/using/games/heretic/), `-opl3`, `-gus` and
`snd_musicdevice` in `strife.cfg` choose where the music plays.

## Settings and saved games

In `~/.local/share/chocolate-doom`: `strife.cfg` and
`chocolate-strife.cfg`, and the `savegames` folder.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Strife_(1996_video_game)).
