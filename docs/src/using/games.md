# Games

Three games are packaged, each with its shareware episode, so they play as
soon as they're installed:

```
doas apk add fbdoom duke3d rott
```

All three run full screen on the framebuffer, with their music on the
OPL3 and their sound effects through ALSA. Start them from the console (the
screen and keyboard), not over SSH, as a user in the `audio`, `video` and
`input` groups (see [Add User](skinkmax-config.md#add-user)).

| Game              | Speed, measured on Skink Max                                 |
| ----------------- | ------------------------------------------------------------ |
| Doom              | 35.25 fps in `-timedemo demo1`: Doom's full speed is 35      |
| Rise of the Triad | 33.7 fps over two minutes of its demos: its full speed is 35 |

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
