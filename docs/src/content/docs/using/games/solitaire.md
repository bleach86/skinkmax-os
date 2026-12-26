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

## Installing it

```
doas apk add solitaire-games
```

It has four games. Each has a menu entry on the desktop.

| Game | Command |
| --- | --- |
| Klondike | `solitaire-klondike` |
| FreeCell | `solitaire-freecell` |
| Spider | `solitaire-spider` |
| Pyramid | `solitaire-pyramid` |

## Playing

They're played with the mouse or the keyboard.

| Key | What it does |
| --- | --- |
| <kbd>F1</kbd> | Show the game's rules |
| <kbd>F2</kbd> | Deal a new game |
| <kbd>Ctrl</kbd>+<kbd>Z</kbd> | Take back a move |
| <kbd>Ctrl</kbd>+<kbd>Q</kbd> | Quit |

The **Game** menu has each game's own choices:

| Game | Choices |
| --- | --- |
| Klondike | How many cards it draws, and how many decks it uses |
| Spider | One, two or four suits |
| FreeCell | The double game |

## Settings

Settings are kept in `~/.local/share/solitaire-sdl`.

For card games in windows on the desktop, see
[Ace of Penguins](/skinkmax-os/using/games/ace-of-penguins/).
