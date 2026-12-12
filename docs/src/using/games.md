# Games

Five games are packaged, so they play as soon as they're installed: three
with their shareware episode, and Tyrian and Abuse, which are free in full:

```
doas apk add fbdoom duke3d rott opentyrian abuse
```

All five run full screen on the framebuffer, with their music on the
OPL3 and their sound effects through ALSA. Start them from the console (the
screen and keyboard), or from a terminal on [the desktop](desktop.md), as
a user in the `audio`, `video` and `input` groups (see
[Add User](skinkmax-config.md#add-user)).

The card games run on the desktop: see [Card games](desktop.md#card-games).

| Game              | Speed, measured on Skink Max                                         |
| ----------------- | -------------------------------------------------------------------- |
| Doom              | 35.25 fps in `-timedemo demo1`: Doom's full speed is 35              |
| Rise of the Triad | 33.7 fps over two minutes of its demos: its full speed is 35         |
| Tyrian            | 34.78 fps over 100 seconds of its first demo: its full speed is 34.8 |
| Abuse             | 15.07 fps over ten seconds of play: its full speed is 15             |

## Doom

```
fbdoom
```

[fbDOOM](https://github.com/maximevince/fbDOOM), with Chocolate Doom's
music code driving the OPL3. Its shareware WAD comes from the
`doom-wad-shareware` package.

**Your own WADs.** Doom looks for its game data (the IWAD) in these
folders, in order:

1. the current folder
2. `$DOOMWADDIR`, and the folders in `$DOOMWADPATH`
3. `~/.local/share/games/doom`
4. `/usr/share/games/doom` (the shareware `doom1.wad`)
5. `/usr/local/share/games/doom`

So the full game's `doom.wad` or `doom2.wad`, copied into
`~/.local/share/games/doom`, is found first. Or name one:
`fbdoom -iwad doom2.wad`.

Settings and saved games are in `~/.fbdoom`.

## Duke Nukem 3D

```
duke3d
```

[JFDuke3D](https://github.com/jonof/jfduke3d), Jonathon Fowler's port,
with Apogee's own OPL3 music code. Its shareware data comes from the
`duke3d-shareware` package, in `/usr/share/games/jfduke3d`.

**The full game.** Copy its `DUKE3D.GRP` (and `DUKE.RTS`, if you have it)
into `~/.jfduke3d`. That folder is searched before the shareware one, so
the full game is used.

Settings, saved games and its log are in `~/.jfduke3d`.

## Rise of the Triad

```
rott
```

[Taradino](https://github.com/fabiangreffrath/taradino), Fabian
Greffrath's port, with the same OPL3 music code as Duke Nukem 3D. Its
shareware episode, The HUNT Begins, comes from the `rott-shareware`
package, in `/usr/share/games/rott`. `rott DEMOEXIT` plays the demos and
quits after them.

**The full game.** Copy its `DARKWAR.WAD`, `DARKWAR.RTL`, `DARKWAR.RTC` and
`REMOTE1.RTS` into `~/.local/share/games/rott`. The full game is used
whenever its `DARKWAR.WAD` is found, in that folder or the shareware's.

Settings and saved games are in `~/.local/share/taradino`, a folder for
each episode (`huntbgin`, `darkwar`).

## Tyrian

```
opentyrian
```

[OpenTyrian](https://github.com/opentyrian/opentyrian), the port of
Tyrian 2.1, with the game's own music player writing to the OPL3 as it did
on DOS. In December it asks whether to turn on its Christmas version;
`opentyrian --no-xmas` skips the question.

**The game's data.** Tyrian 2.1 has been freeware since 2004, but its
release doesn't clearly allow it to be passed on in a package, so the
`tyrian-data` package (installed with `opentyrian`) downloads it while it
installs: `tyrian21.zip` from [camanis.net](https://camanis.net/tyrian/),
checked and unpacked into `/usr/share/games/tyrian`. That needs the
network. If the download fails, the install says so; try again with:

```
doas apk fix tyrian-data
```

Removing `tyrian-data` leaves the downloaded files behind. Remove them
with `doas rm -r /usr/share/games/tyrian`.

Settings and saved games are in `~/.config/opentyrian`.

## Abuse

```
abuse
```

[Abuse](https://github.com/Xenoveritas/abuse), Crack dot Com's run and
gun, which its makers released into the public domain, all but its sound.
Move with the arrow keys or WASD and aim with the mouse: the left button
fires, the right one uses your special power and the wheel changes
weapons. A pad works as well: the d-pad or left stick moves, the right
stick aims, the right shoulder button fires and the left one uses the
special power; A is up (jump), B is down, X and Y change weapons, Start
is Enter and Select is Esc. The first time you play, it asks you to pick
the darkest grey you can see on your screen.

**The sound effects and music.** These are Bobby Prince's, and weren't
put in the public domain with the rest of the game: he allows them to be
copied unchanged, but not clearly in a package. So the `abuse-sfx` package (installed with
`abuse`) downloads them while it installs: Abuse 0.8's release from
[abuse.zoy.org](http://abuse.zoy.org/wiki/download), checked and unpacked
into `/usr/share/games/abuse`. That needs the network. If the download
fails, the install says so; try again with:

```
doas apk fix abuse-sfx
```

Removing `abuse-sfx` leaves the downloaded files behind. Remove them with
`doas rm -r /usr/share/games/abuse/sfx /usr/share/games/abuse/music`.

Settings and saved games are in `~/.abuse`.
