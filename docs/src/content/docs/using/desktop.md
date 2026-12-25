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

![The desktop: IceWM with fastfetch and htop in two terminals, and the taskbar along the bottom](../../../assets/desktop.png)

The screen is 640×480 and drawn by the CPU alone, so keep to a window or
two at a time.

Games from [Games](/skinkmax-os/using/games/) can be started from a terminal on the
desktop. Each takes the whole screen while it runs; the desktop comes back
when you quit it.

## Card games

[Ace of Penguins](/skinkmax-os/using/games/ace-of-penguins/) has
Klondike, FreeCell, Minesweeper and eight more small games in windows of
their own, in IceWM's Game folder.

## Starting something else

`startx` runs the file `.xinitrc` in your home folder if there is one,
and IceWM if not. To start something of your own, make `.xinitrc` end
with the program that runs your session, and make it executable:

```
#!/bin/sh
exec icewm-session
```
