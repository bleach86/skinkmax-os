---
title: "Games"
---

Six games are packaged. They run at or near their full speed, with their
music on the OPL3 synthesiser, or on the Gravis Ultrasound for Cave Story:

| Game                | Package      | Command      | Comes with                          |
| ------------------- | ------------ | ------------ | ----------------------------------- |
| Doom                | `fbdoom`     | `fbdoom`     | the shareware episode               |
| Duke Nukem 3D       | `duke3d`     | `duke3d`     | the shareware episode               |
| Rise of the Triad   | `rott`       | `rott`       | the shareware episode               |
| Tyrian 2.1          | `opentyrian` | `opentyrian` | the whole game, downloaded as it installs |
| Abuse               | `abuse`      | `abuse`      | the whole game; its sound downloaded as it installs |
| Cave Story          | `cavestory`  | `cavestory`  | the whole game, downloaded as it installs |

Install the ones you want:

```
doas apk add fbdoom duke3d rott opentyrian abuse cavestory
```

Run them from a console, or from a terminal on [the desktop](/skinkmax-os/using/desktop/).
Each fills the screen; quitting the game brings you back.

Users made by the first boot or by skinkmax-config can play them. A user
added another way needs the groups for sound, the screen and the pads:
see [Users](/skinkmax-os/using/settings/#users).

For the full versions of Doom, Duke Nukem 3D and
Rise of the Triad, copy your own game files in as below: copy them over
the network or on the card (see [Moving files](/skinkmax-os/using/files/)).

## Doom

Your own WADs go in `~/.local/share/games/doom`. That folder is searched
before the shareware's, so `doom.wad` or `doom2.wad` there is the game
`fbdoom` starts. With several, name one:

```
fbdoom -iwad doom2.wad
```

Settings and saved games are in `~/.fbdoom`.

## Duke Nukem 3D

For the full game, copy its `DUKE3D.GRP`, and `DUKE.RTS` if you have
it, into `~/.jfduke3d`. That folder is searched before the shareware's.

Settings and saved games are in `~/.jfduke3d`.

## Rise of the Triad

For the full game (The Dark War), copy its `DARKWAR.WAD`, `DARKWAR.RTL`,
`DARKWAR.RTC` and `REMOTE1.RTS` into `~/.local/share/games/rott`.

Settings and saved games are in `~/.local/share/taradino`.

## Tyrian

The game is free, but its data can't be shipped in a package, so
installing `opentyrian` downloads it from
[camanis.net](https://camanis.net/tyrian/). If the network was down and
the download failed, the install says so; try again with:

```
doas apk fix tyrian-data
```

In December it asks whether to play its Christmas version;
`opentyrian --no-xmas` skips the question.

Settings and saved games are in `~/.config/opentyrian`.

## Abuse

Its sound and music can't be shipped in a package either, so installing
`abuse` downloads them from [abuse.zoy.org](http://abuse.zoy.org). If that
failed:

```
doas apk fix abuse-sfx
```

Abuse is played with the keyboard and mouse together: the arrow keys or
WASD move, the mouse aims, the left button fires, the right button uses
your special power, and the wheel changes weapons. With a pad: the
left stick or d-pad moves, the right stick aims, R fires, L uses the
special power, A is up (jump), B is down, X and Y change weapons, Start is
Enter and Select is Esc.

The first time it runs, it asks you to pick the darkest grey you can see.

Settings and saved games are in `~/.abuse`.

## Cave Story

The game is freeware, but its data can't be shipped in a package, so
installing `cavestory` downloads it from
[cavestory.one](https://www.cavestory.one). If that failed:

```
doas apk fix cavestory-data
```

The arrow keys move, Z jumps, X fires, A and S change weapons, Q opens the
inventory, W the map, and Esc the menu. A pad works once you give it its
buttons in the menu's Options, Controls.

Settings and saved games are in `~/.local/share/nxengine`.

## Second Reality

Future Crew's 1993 demo is packaged too:

```
doas apk add secondreality
secondreality
```

It plays in VGA's 400-line modes at 70 Hz, as it did on a PC (see
[Video](/skinkmax-os/reference/video/) for what that needs of an HDMI
screen), with its music on the Gravis Ultrasound. Esc quits; at the end
it scrolls its closing text until you do. `secondreality 2` to
`secondreality 5` start further in.

## Removing the downloaded data

Removing `opentyrian`, `abuse` or `cavestory` leaves the downloaded files
behind. To remove them as well:

```
doas rm -r /usr/share/games/tyrian
doas rm -r /usr/share/games/abuse/sfx /usr/share/games/abuse/music
doas rm -r /usr/share/games/cavestory
```
