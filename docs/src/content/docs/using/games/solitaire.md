---
title: "Solitaire"
game:
  packages: ["solitaire-games"]
  commands: ["solitaire-klondike", "solitaire-freecell", "solitaire-spider", "solitaire-pyramid"]
  port:
    name: "Jason Brian Hall's Solitaire"
    url: "https://github.com/jasonbrianhall/solitaire"
    licence: "MIT and GPL-2.0 or later"
  comesWith: "all four whole games"
  screenshot: "../../../../assets/games/solitaire.png"
  screenshotAlt: "Klondike on Skink Max: two aces up on the foundations"
---

```
doas apk add solitaire-games
```

Klondike, FreeCell, Spider and Pyramid, played with the mouse or the
keyboard. Each has a menu entry on the desktop.

F1 shows a game's rules, F2 deals a new one, Ctrl+Z takes back a move and
Ctrl+Q quits. The Game menu has each game's own choices: how many cards
Klondike draws and how many decks it uses, Spider's one, two or four suits,
and FreeCell's double game.

Settings are in `~/.local/share/solitaire-sdl`.

For card games in windows on the desktop, see
[Ace of Penguins](/skinkmax-os/using/games/ace-of-penguins/).
