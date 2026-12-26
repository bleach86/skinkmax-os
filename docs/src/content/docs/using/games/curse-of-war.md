---
title: "Curse of War"
game:
  developer: "Alexey Nikolaev"
  released: "2013"
  packages: ["curseofwar"]
  commands: ["curseofwar"]
  port:
    name: "Curse of War"
    url: "https://github.com/a-nikolaev/curseofwar"
    licence: "GPL-3.0 or later"
  comesWith: "the whole game"
  screenshot: "../../../../assets/games/curse-of-war.png"
  screenshotAlt: "Curse of War on Skink Max, in the console: the map with towns, flags and gold"
---

## Installing it

```
doas apk add curseofwar
```

Type `curseofwar` to play.

## Playing

Curse of War is a real-time strategy game. It plays in a console, or in
a terminal on the desktop: its menu entry opens one.

Its keys are listed at the foot of the screen.

On the console the map is 19 tiles wide, so that it fits. A terminal
with room for more gets the full 21.

Normal speed and the slower speeds run as they should. The faster speeds
are held back by the CPU: Fastest runs at about a quarter of its rate.

## Settings

| Option | What it does |
| --- | --- |
| `-W`, `-H` | Choose other map sizes |
| `-h` | List the other options |

More about the game: [its source code's history](https://github.com/a-nikolaev/curseofwar).
