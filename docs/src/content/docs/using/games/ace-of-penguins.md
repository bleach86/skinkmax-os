---
title: "Ace of Penguins"
game:
  developer: "DJ Delorie"
  packages: ["ace-of-penguins"]
  commands: ["solitaire", "freecell", "spider", "golf", "canfield", "thornq", "minesweeper", "mastermind", "merlin", "pegged", "taipei"]
  port:
    name: "Ace of Penguins 1.4"
    url: "http://www.delorie.com/store/ace/"
    licence: "GPL-2.0 or later"
  comesWith: "all eleven games"
  screenshot: "../../../../assets/games/ace-of-penguins.png"
  screenshotAlt: "Ace of Penguins' Klondike on the desktop, an ace of hearts up"
---

## Installing it

```
doas apk add ace-of-penguins
```

These are eleven small games for [the desktop](/skinkmax-os/using/desktop/),
each in a window of its own.

## Playing

Start one from IceWM's menu: they're in the Game folder, each named
"Penguin" and the game. Or type its command in a terminal on the desktop:

| Command       | Game                                   |
| ------------- | -------------------------------------- |
| `solitaire`   | Klondike                               |
| `freecell`    | FreeCell                               |
| `spider`      | Spider                                 |
| `golf`        | Golf                                   |
| `canfield`    | Canfield                               |
| `thornq`      | Thornq, a solitaire                    |
| `minesweeper` | Minesweeper                            |
| `mastermind`  | Mastermind                             |
| `merlin`      | Merlin, a puzzle of nine cells         |
| `pegged`      | Peg solitaire                          |
| `taipei`      | Taipei, a mahjong solitaire            |

They're all played with the mouse.

| Key | What it does |
| --- | --- |
| <kbd>F1</kbd> or <kbd>H</kbd> | Show the game's rules, in every game but Canfield |

## Ace of Penguins or Solitaire

[Solitaire](/skinkmax-os/using/games/solitaire/) is another package. It
has Klondike, FreeCell, Spider and Pyramid, on the whole screen. It runs
from a console as well as on the desktop.

You can install the two together. Their commands are different:

| Game | Ace of Penguins | Solitaire |
| --- | --- | --- |
| Klondike | `solitaire` | `solitaire-klondike` |
| FreeCell | `freecell` | `solitaire-freecell` |
