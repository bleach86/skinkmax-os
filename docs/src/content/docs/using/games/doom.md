---
title: "Doom"
game:
  developer: "id Software"
  publisher: "id Software"
  released: "10 December 1993, for MS-DOS"
  packages: ["doom"]
  commands: ["doom", "doom-setup"]
  port:
    name: "Chocolate Doom"
    url: "https://www.chocolate-doom.org"
    licence: "GPL-2.0 or later"
  comesWith: "the shareware episode"
  screenshot: "../../../../assets/games/doom.png"
  screenshotAlt: "Doom on Skink Max: the shotgun against a demon, in Knee-Deep in the Dead"
---

```
doas apk add doom
```

Doom starts with its shareware episode, Knee-Deep in the Dead. Doom
Setup, in the desktop's Settings menu or `doom-setup` in a console, sets
up its sound, keys, mouse and pad, and which game it plays.

## Your own WADs

Copy `doom.wad`, `doom2.wad`, `tnt.wad` or `plutonia.wad` into
`~/.local/share/games/doom`. Doom Setup's Game list, at the top of its
main menu, picks the one `doom` plays; until you pick one it plays Doom II
first, then Final Doom, then Doom, then the shareware. To play another
just once:

```
doom -iwad doom2.wad
```

## Doom Setup

Its main menu has the game to play, then Configure Display, Sound,
Keyboard, Mouse and Gamepad/Joystick, and Compatibility. Save parameters
and launch DOOM saves them and plays; Esc quits, asking whether to save.
Configure Display has only the exit screen: Show ENDOOM screen on exit.

![Doom Setup's main menu, with the shareware picked as the game](../../../../assets/games/doom-setup.png)

## Playing

The arrow keys move, Ctrl fires, Space opens doors and works switches,
Shift runs and Alt strafes; 1 to 7 pick a weapon, Tab shows the map and
Esc opens the menu. F2 saves, F3 loads and F10 quits. The mouse turns
and fires.

The first pad works as soon as it's plugged in. The first time Doom runs
it sets the pad up, as Doom Setup would:

- On a pad with two sticks and four shoulder buttons, the left stick
  moves and strafes and the right stick turns; the right trigger fires
  and the left trigger runs, B uses, LB and RB change weapon, Y shows the
  map and Start opens the menu.
- On a pad with four shoulder buttons and one stick, the d-pad or stick
  moves and turns, X fires, A runs, B uses, LB and RB strafe, the
  triggers change weapon, Back shows the map and Start opens the menu.
- On other pads, as on the SNES: the same, but Y changes weapon.

Configure Gamepad/Joystick in Doom Setup changes the buttons.

Quitting shows the game's closing text screen, ENDOOM; a key closes it.

![The shareware's ENDOOM screen](../../../../assets/games/doom-endoom.png)

## Sound

Its music and sound effects are on the Gravis Ultrasound. `doom -opl3`
plays the music on the OPL3; to keep it there, pick OPL in Doom Setup's
Configure Sound, and `doom -gus` overrides that.

## Settings and saved games

Settings are in `~/.local/share/chocolate-doom`, in `default.cfg` and
`chocolate-doom.cfg`; saved games in its `savegames` folder, a folder
for each game.

Saved games from fbdoom, the port packaged before, appear in the load
menu of the game they belong to; `fbdoom` still starts `doom`.

Release details: [Wikipedia](https://en.wikipedia.org/wiki/Doom_(1993_video_game)).
