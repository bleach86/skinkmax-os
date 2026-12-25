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

```
doas apk add curseofwar
```

A real-time strategy game that plays in a console, or in a terminal on
the desktop (its menu entry opens one). Its keys are listed at the foot
of the screen.

On the console the map is 19 tiles wide, so that it fits; a terminal
with room for more gets the full 21. `-W` and `-H` choose other sizes,
and `curseofwar -h` lists the other options. Normal speed and slower
run as they should; the faster speeds are limited by the CPU, and
Fastest runs at about a quarter of its rate.

Release details: [its source code's history](https://github.com/a-nikolaev/curseofwar).
