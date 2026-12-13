---
title: "Keyboard, mouse and pads"
---

Skink Max uses the keyboard, mouse and pads plugged into the MiSTer, as
any core does.

## The keyboard

Set its layout in the first boot, or later in
[skinkmax-config](/skinkmax-os/using/settings/): Localisation Options → Keyboard. The
MiSTer keeps F12 for its OSD, so programs never see that key.

## The mouse

The mouse works on [the desktop](/skinkmax-os/using/desktop/) and in the games that use
one, with its wheel and extra buttons. On the console it does nothing.

## Pads

Up to six pads, as the MiSTer's players 1 to 6. Player 1 is always the
first pad, so games that take one pad use player 1's.

Skink Max names the buttons as a SNES pad does: A on the right, B at the
bottom, X at the top, Y on the left, then L, R, Select and Start. Map your
pad's buttons to those in the MiSTer's OSD, as for any core. The d-pad and both sticks work; on a pad without sticks,
the d-pad works as the left stick too.

To see what a pad sends, install `evtest` and run `evtest`, then pick
the pad from its list.
