---
title: "The desktop"
---

For windows, a mouse pointer and a taskbar, install the desktop: the X
window system with the [IceWM](https://ice-wm.org) window manager and a
terminal. It takes about 500 MB of the card.

```
doas apk add skinkmax-desktop
```

## Starting and leaving it

Log in at a console and type:

```
startx
```

The taskbar appears along the bottom after about half a minute. The
button at its left opens the menu: a terminal, the games, and **Logout**,
which closes the desktop and takes you back to the console.

The screen is 640×480 and drawn by the CPU alone, so keep to a window or
two at a time.

Games from [Games](/skinkmax-os/using/games/) can be started from a terminal on the
desktop. Each takes the whole screen while it runs; the desktop comes back
when you quit it.

## Card games

[Ace of Penguins](http://www.delorie.com/store/ace/) is a set of small
games for the desktop:

```
doas apk add ace-of-penguins
```

They're in IceWM's menu, in the Game folder, each named "Penguin" and the
game, or start them from a terminal:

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
| `merlin`      | Merlin, a puzzle of nine cells        |
| `pegged`      | Peg solitaire                          |
| `taipei`      | Taipei, a mahjong solitaire            |

F1 or H shows a game's rules (all but Canfield's).

For Klondike, FreeCell, Spider and Pyramid on the whole screen, see
[Solitaire](/skinkmax-os/using/games/solitaire/).

## Starting something else

`startx` runs the file `.xinitrc` in your home folder if there is one,
and IceWM if not. To start something of your own, make `.xinitrc` end
with the program that runs your session, and make it executable:

```
#!/bin/sh
exec icewm-session
```
