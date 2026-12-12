# The desktop

A desktop is there for when you want windows: X.Org on the framebuffer,
with [IceWM](https://ice-wm.org) for its taskbar, menus and windows. It
isn't installed on the card. To add it:

```
doas apk add skinkmax-desktop
```

That brings in the X server with its framebuffer and input drivers,
IceWM, the DejaVu fonts and `urxvt` for a terminal, about 500 MB in all.

## Starting it

Log in on the console (the screen and keyboard) and type:

```
startx
```

IceWM's taskbar shows after about half a minute. Its menu
(the button at the bottom left) opens a terminal, and has Logout, which
takes you back to the console. Any user in the `video` and `input` groups
can start it; see [Add User](skinkmax-config.md#add-user).

The screen is 640x480 with 16-bit colour, drawn by the CPU: there's no
graphics chip. With nothing happening, X and IceWM use about 5% of the
CPU between them, and with a terminal open, 378 MB of the 441 MB of
memory is still available.

The games start from a terminal on the desktop as they do from the
console. Each takes a screen of its own while it runs, and the desktop
comes back when you quit.

## Your own session

`startx` runs `~/.xinitrc` if you have one, and IceWM if you don't. To
start something else, make it executable and end it with the program
that runs your session:

```
#!/bin/sh
exec icewm-session
```

The `startx` is `skinkmax-desktop`'s: Chimera's needs everyone to make
that file, so ours is Chimera's with IceWM to fall back on.
