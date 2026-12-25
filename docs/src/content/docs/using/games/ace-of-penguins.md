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

```
doas apk add ace-of-penguins
```

Eleven small games in windows of their own, for
[the desktop](/skinkmax-os/using/desktop/), played with the mouse. They're
in IceWM's menu, in the Game folder, each named "Penguin" and the game, or
start them from a terminal on the desktop:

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

F1 or H shows a game's rules (all but Canfield's).

## Ace of Penguins or Solitaire

[Solitaire](/skinkmax-os/using/games/solitaire/) is another package, with
Klondike, FreeCell, Spider and Pyramid on the whole screen, from a console
as well as the desktop. The two can be installed together: Ace of
Penguins' Klondike is `solitaire` and FreeCell `freecell`, while
Solitaire's are `solitaire-klondike` and `solitaire-freecell`.
