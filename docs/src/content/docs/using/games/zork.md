---
title: "Zork I, II and III"
game:
  developer: "Infocom"
  publisher: "Personal Software, then Infocom"
  released: "Zork I in December 1980, II in 1981, III in 1982"
  packages: ["zork"]
  commands: ["zork1", "zork2", "zork3"]
  port:
    name: "Frotz"
    url: "https://gitlab.com/DavidGriffith/frotz"
    licence: "GPL-2.0 or later"
  comesWith: "all three whole games"
  screenshot: "../../../../assets/games/zork.png"
  screenshotAlt: "Zork I on Skink Max, in the console: the first moves west and north of the house"
---

```
doas apk add zork
```

Infocom's text adventures come whole, as Microsoft released them under
the MIT licence in November 2025. `zork1`, `zork2` and `zork3` start
them, in a console, or in a terminal on the desktop (each has a menu
entry). Typing `save` in a game saves it in `~/.local/share/zork`, each
player's own.

## Other text adventures

Frotz plays them, and also Infocom's other games and the many written
since for the same Z-machine. For those, copy in the story file (such
as `ZORK1.DAT`, or a `.z3`, `.z5` or `.z8` file) and start it with
Frotz:

```
frotz story.z5
```

Saving then offers a file named after the story, in the folder you
started Frotz from. Options go in `~/.frotzrc`, as `man frotz`
describes. Frotz will not run as root.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Zork) and
[Microsoft's announcement](https://opensource.microsoft.com/blog/2025/11/20/preserving-code-that-shaped-generations-zork-i-ii-and-iii-go-open-source/).
