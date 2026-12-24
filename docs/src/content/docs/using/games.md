---
title: "Games"
---

Thirty games are packaged. They run at or near their full speed, with
their music on the Gravis Ultrasound or the OPL3 synthesiser. Where a game
can play it on either, its section below says how to choose:

| Game                | Package      | Command      | Comes with                          |
| ------------------- | ------------ | ------------ | ----------------------------------- |
| Commander Keen 1    | `keen1`      | `keen1`      | the whole game                      |
| Commander Keen 2    | `keen2`      | `keen2`      | nothing: it needs your own game files |
| Commander Keen 3    | `keen3`      | `keen3`      | nothing: it needs your own game files |
| Commander Keen 4    | `keen4`      | `keen4`      | the shareware episode               |
| Commander Keen 5    | `keen5`      | `keen5`      | nothing: it needs your own game files |
| Commander Keen 6    | `keen6`      | `keen6`      | nothing: it needs your own game files |
| Wolfenstein 3D      | `wolf3d`     | `wolf3d`     | the shareware episode               |
| Doom                | `fbdoom`     | `fbdoom`     | the shareware episode               |
| Freedoom            | `freedoom`   | `freedoom1`, `freedoom2` | both whole games        |
| Duke Nukem 3D       | `duke3d`     | `duke3d`     | the shareware episode               |
| Rise of the Triad   | `rott`       | `rott`       | the shareware episode               |
| Shadow Warrior      | `sw`         | `sw`         | the shareware episode, downloaded as it installs |
| Heretic             | `heretic`    | `heretic`    | the shareware episode               |
| Hexen               | `hexen`      | `hexen`      | the four-level demo, downloaded as it installs |
| Strife              | `strife`     | `strife`     | nothing: it needs your own game files |
| Tyrian 2.1          | `opentyrian` | `opentyrian` | the whole game, downloaded as it installs |
| Raptor: Call of the Shadows | `raptor` | `raptor` | the shareware episode               |
| Cosmo's Cosmic Adventure | `cosmo` | `cosmo`   | the shareware episode               |
| Xargon              | `xargon`     | `xargon1`, `xargon2`, `xargon3` | the whole game          |
| Jazz Jackrabbit     | `openjazz`   | `openjazz`   | the shareware episode               |
| Abuse               | `abuse`      | `abuse`      | the whole game; its sound downloaded as it installs |
| Cave Story          | `cavestory`  | `cavestory`  | the whole game, downloaded as it installs |
| The Ur-Quan Masters | `urquan`     | `urquan`     | the whole game                      |
| Ultima IV           | `xu4`        | `xu4`        | nothing: it needs your own game files |
| NetHack             | `nethack`    | `nethack`    | the whole game                      |
| Zork I, II and III  | `zork`       | `zork1`, `zork2`, `zork3` | all three whole games  |
| Curse of War        | `curseofwar` | `curseofwar` | the whole game                      |
| Klondike, FreeCell, Spider and Pyramid | `solitaire-games` | `solitaire-klondike`, `solitaire-freecell`, `solitaire-spider`, `solitaire-pyramid` | all four whole games |
| Command & Conquer   | `vanillatd`  | `vanillatd`  | nothing: it needs the freeware game files |
| Red Alert           | `vanillara`  | `vanillara`  | nothing: it needs the freeware game files |

Install the ones you want:

```
doas apk add keen1 keen2 keen3 keen4 keen5 keen6 wolf3d fbdoom freedoom duke3d rott sw heretic hexen strife opentyrian raptor cosmo xargon openjazz abuse cavestory urquan xu4 nethack zork curseofwar solitaire-games vanillatd vanillara
```

Run them from a console, or from a terminal on [the desktop](/skinkmax-os/using/desktop/).
Each fills the screen; quitting the game brings you back.

Users made by the first boot or by skinkmax-config can play them. A user
added another way needs the groups for sound, the screen and the pads:
see [Users](/skinkmax-os/using/settings/#users).

For the full versions of Commander Keen 4, Wolfenstein 3D, Doom, Duke
Nukem 3D, Rise of the Triad, Shadow Warrior, Heretic, Hexen, Raptor, Cosmo and Jazz Jackrabbit, copy your own game files
in as below: copy them over the network or on the card (see [Moving files](/skinkmax-os/using/files/)).

## Commander Keen 1, 2 and 3

Invasion of the Vorticons, played by Chocolate Keen: Marooned on Mars
(`keen1`), The Earth Explodes (`keen2`) and Keen Must Die! (`keen3`).
Keen 1 comes whole. For Keen 2 or 3, copy `KEEN2.EXE` and the `.CK2`
files, or `KEEN3.EXE` and the `.CK3` files, into
`~/.local/share/games/keen2` or `keen3`. They must be version 1.31, as
in GOG's and Steam's Commander Keen Complete Pack.

The arrow keys move, Ctrl jumps, Alt pogoes and both together fire;
Enter picks from the menus and Esc asks whether to quit. F1 shows the
help, F2 turns the sound on or off, F3 changes the keys and F5 saves
the game.

Its sound is the PC speaker's beeps, played on the Gravis Ultrasound.

Settings and saved games are in `~/.local/share/chocolate-keen`.

## Commander Keen 4, 5 and 6

Goodbye, Galaxy!, played by Omnispeak: Secret of the Oracle (`keen4`),
The Armageddon Machine (`keen5`) and Aliens Ate My Baby Sitter!
(`keen6`). Keen 4 comes with its shareware episode. For a full game,
copy its `GAMEMAPS`, `EGAGRAPH` and `AUDIO` files (`.CK4`, `.CK5` or
`.CK6`) into `~/.local/share/games/keen4`, `keen5` or `keen6`.

They must be the EGA versions Omnispeak plays: version 1.4 of Keen 4
and 5, as in GOG's and Steam's Commander Keen Complete Pack, and version
1.4 or 1.5 of Keen 6, which isn't in the pack. Other versions crash.

Keen 6 asks the original's copy-protection question as a game starts;
`keen6 /NOCOPY` skips it.

The arrow keys move, Ctrl jumps, Alt pogoes, Space fires and Enter
shows the status screen; F5 and F9 save and load quickly. With a pad:
the d-pad or left stick moves, A jumps, B pogoes, X fires, Back shows
the status screen and Y opens the menu. Keys and buttons can be
changed in the menu's Configure.

Its music and sound effects are on the OPL3, as with an AdLib; if you
pick the PC speaker for the effects, they play on the Gravis
Ultrasound.

Settings and saved games are in `~/.local/share/omnispeak`.

## Wolfenstein 3D

For the full game, copy its `.WL6` files into
`~/.local/share/games/wolf3d`; `wolf3d` plays it in place of the
shareware. Spear of Destiny's `.SOD` files go there too; start it with
`wolf3d --game sod`.

Its sound is a PC's with an AdLib and a Sound Blaster: the music and
sound effects on the OPL3, the voices and gunfire on the Gravis
Ultrasound.

Settings and saved games are in `~/.local/share/intenseflow`.

## Doom

Your own WADs go in `~/.local/share/games/doom`. That folder is searched
before the shareware's, so `doom.wad` or `doom2.wad` there is the game
`fbdoom` starts. With several, name one:

```
fbdoom -iwad doom2.wad
```

Its music is on the OPL3 and its sound effects on the Sound Blaster.
`fbdoom -gus` plays the music on the Gravis Ultrasound; to keep it there,
set `snd_musicdevice` to `5` in `~/.fbdoom/default.cfg`.

Settings and saved games are in `~/.fbdoom`.

## Freedoom

Two complete games made for Doom's engine, free to share: Phase 1, four
episodes as in Doom, and Phase 2, one long campaign as in Doom II.
`freedoom1` and `freedoom2` start them in fbdoom, and both have menu
entries. They share fbdoom's settings and saved games in `~/.fbdoom`.

## Duke Nukem 3D

For the full game, copy its `DUKE3D.GRP`, and `DUKE.RTS` if you have
it, into `~/.jfduke3d`. That folder is searched before the shareware's.

Its music and sound effects are on the Gravis Ultrasound. `duke3d -opl3`
plays the music on the OPL3; to keep it there, set `MusicDevice` to `9`
under `[Sound Setup]` in `~/.jfduke3d/duke3d.cfg`.

Settings and saved games are in `~/.jfduke3d`.

## Rise of the Triad

For the full game (The Dark War), copy its `DARKWAR.WAD`, `DARKWAR.RTL`,
`DARKWAR.RTC` and `REMOTE1.RTS` into `~/.local/share/games/rott`.

Its music and sound effects are on the Gravis Ultrasound. For the music
on the OPL3, pick ADLIB MUSIC in the game's sound menu.

Settings and saved games are in `~/.local/share/taradino`.

## Shadow Warrior

Its shareware episode can't be shipped in a package, so installing `sw`
downloads it from a mirror of [3D Realms' site](https://www.gamers.org/pub/mirrors/ftp.3drealms.com/share/).
If that failed:

```
doas apk fix sw-shareware
```

For the full game, copy its `SW.GRP` into `~/.jfsw`. That folder is
searched before the shareware's.

Its music and sound effects are on the Gravis Ultrasound. `sw -opl3`
plays the music on the OPL3; to keep it there, set `MusicDevice` to `9`
under `[Sound Setup]` in `~/.jfsw/sw.cfg`.

Settings and saved games are in `~/.jfsw`.

## Heretic and Hexen

Hexen's demo can't be shipped in a package, so installing `hexen`
downloads it from [idgames](https://www.gamers.org/pub/idgames/idstuff/hexen/).
If that failed:

```
doas apk fix hexen-demo
```

For the full games, copy `heretic.wad` or `hexen.wad` into
`~/.local/share/games/doom`. That folder is searched before the
shareware's and the demo's.

Both are played with the keyboard and mouse; pads aren't supported. As
well as Doom's keys: `[` and `]` pick from the inventory and Enter uses
it, Page Down, Delete and End look up, down and ahead, and Page Up,
Insert and Home fly up, down and level. In Hexen, `/` jumps.

Their music and sound effects are on the Gravis Ultrasound. `-opl3`
plays the music on the OPL3; to keep it there, set `snd_musicdevice` to
`3` in `heretic.cfg` or `hexen.cfg` (`5` is the Gravis Ultrasound), and
`-gus` overrides that. A settings file from before the Gravis Ultrasound
played the music has `3`.

Settings and saved games are in `~/.local/share/chocolate-doom`.

## Strife

Strife needs the full game's `strife1.wad` and `voices.wad` (its spoken
dialogue): Strife: Veteran Edition, sold on Steam and GOG, has both in
its folder. Copy them into `~/.local/share/games/doom`. Its shareware
demo isn't a version Chocolate Strife plays.

As well as Doom's keys: A jumps, Page Up and Page Down look up and
down, Insert and Delete pick from the inventory, Enter uses it and
Backspace drops it, H uses a health item, W shows your mission and K
your keys.

Its music and sound effects are on the Gravis Ultrasound. As with
Heretic and Hexen, `-opl3`, `-gus` and `snd_musicdevice` in `strife.cfg`
choose where the music plays.

Settings and saved games are in `~/.local/share/chocolate-doom`.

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

Its music is on the OPL3 and its sound effects on the Sound Blaster.

Settings and saved games are in `~/.config/opentyrian`.

## Raptor: Call of the Shadows

For the full game, copy its `FILE0000.GLB` to `FILE0004.GLB` into
`~/.local/share/Raptor`. That folder is searched before the
shareware's. They must be version 1.2 or later.

The arrow keys move, Ctrl fires, Alt fires the special weapon, Space
changes it and Right Shift drops a mega bomb. To play with the mouse or
a pad, set `Control=1` (mouse) or `Control=2` (pad) under `[Setup]` in
`~/.local/share/Raptor/SETUP.INI`; it's written the first time the game
runs. DOS Raptor's setup program isn't included.

Its music and sound effects are on the Gravis Ultrasound. `raptor -opl3`
plays the music on the OPL3; to keep it there, set `CardType` to `5`
under `[Music]` in `SETUP.INI` (`3` is the Gravis Ultrasound), and
`-gus` overrides that. Quitting shows the game's closing text screen in
the console.

Settings and saved games are in `~/.local/share/Raptor`.

## Cosmo's Cosmic Adventure

Played by Cosmo-Engine. For episodes 2 and 3, copy `COSMO2.STN` and
`COSMO2.VOL`, or `COSMO3.STN` and `COSMO3.VOL`, into
`~/.local/share/games/cosmo`, and start them with `cosmo -ep2` or
`cosmo -ep3`.

The arrow keys move, Ctrl jumps and Alt drops a bomb; with a pad, the
d-pad or stick moves, A jumps, B drops a bomb and Start opens the menu.
Esc or F1 opens the menu, to save, load or quit. Cosmo-Engine also binds
keys it uses for testing: during play, the B key adds a bomb, G turns god
mode on or off, W warps to another level and H turns its hack mover on or
off.

Its music is on the OPL3 and its sound effects, the PC speaker's beeps,
on the Gravis Ultrasound. Quitting shows the game's closing text screen.

Settings, high scores and saved games are in
`~/.local/share/cosmo-engine`.

## Xargon

Played from the game's own source code. Its three volumes are separate
commands: `xargon1` for Beyond Reality, `xargon2` for The Secret Chamber
and `xargon3` for Xargon's Fury.

The arrow keys move and climb, Ctrl or Alt jumps and Shift fires. Enter
shows the inventory, F1 the help and P pauses; Esc opens the menu, to
save, load or quit. With a pad, the d-pad or stick moves, A jumps, B or X
fires, Y or Select shows the inventory and Start opens the menu.

Its music is on the OPL3 and its sound effects on the Gravis Ultrasound.

Settings and saved games are in `~/.local/share/xargon`.

## Jazz Jackrabbit

Played by OpenJazz. For the full game, all six episodes, copy the files
of your installed game, the folder with `JAZZ.EXE`, into
`~/.local/share/openjazz`. That folder is searched before the
shareware's.

The arrow keys move, Space jumps, Alt fires, Right Ctrl changes weapon,
P pauses and Esc opens the menu. Setup Options in the main menu changes
the keys and the joystick's buttons. During play, F9 shows the frame
rate.

Its music is on the Gravis Ultrasound, and its sound effects are
sampled sound. When another program has the GUS, the music is mixed
with the sound effects instead.

Save Game and Load Game are in the menu that Esc opens during play. A
save takes the character's name, which Setup Options, Character, Name
changes. The DOS game's saves, `SAVE.0` to `SAVE.3`, load too if you
copy them in with the game files.

Settings and saved games are in `~/.config/openjazz`.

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

Its music is on the Gravis Ultrasound and its sound effects on the
Sound Blaster. `abuse -opl3` plays the music on the OPL3; to keep it
there, set `opl3=1` in `~/.abuse/abuserc`.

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

Its music is on the Gravis Ultrasound and its sound effects on the Sound
Blaster.

Settings and saved games are in `~/.local/share/nxengine`.

## The Ur-Quan Masters

The free release of Star Control II. Its music and sound effects play
on the Gravis Ultrasound, as on DOS. Pads work as soon as they're
plugged in; keys and buttons can be changed in the game's Setup.

Battles zoom in steps, as on the PC. Setup offers the 3DO version's
smooth zoom, but it stalls battles here, so leave it on PC.

Settings and saved games are in `~/.uqm`.

## Ultima IV

Quest of the Avatar, played by xu4. It needs the DOS version's files,
the folder with `AVATAR.EXE` in it: GOG sells the game. Copy that
folder into `~/.local/share/xu4` as `ultima4`, or its zip as
`ultima4.zip`.

Its music is the Apple II version's score, its parts to the left and
right as the Apple's two sound chips played them, on the Gravis
Ultrasound; Music Device in the Sound Options menu moves it to the OPL3.
The sound effects are on the Sound Blaster.

Ultima IV is played with the keyboard: the arrow keys move and each
letter is a command (A attacks, T talks, and so on), as in the manual.
With a pad: the d-pad or left stick moves, A is Enter, B is Esc and X is
Space. Pause pauses; Alt+X quits.

Esc at the title screen's menu opens the game browser. There,
U4-Upgrade plays the game with the fan-made VGA upgrade's graphics,
which comes with the package; Ultima-IV goes back to the original's.

Settings and saved games are in `~/.config/xu4`.

## NetHack

NetHack 5.0 plays in a console, or in a terminal on the desktop (its
menu entry opens one). Its options go in `~/.nethackrc`, as the
[Guidebook](https://www.nethack.org/v500/Guidebook.html) describes.

Saved games and the high scores are in `~/.local/share/nethack`, each
player's own.

## Zork and other text adventures

Zork I, II and III, Infocom's text adventures, come whole, as Microsoft
released them in 2025. `zork1`, `zork2` and `zork3` start them, in a
console, or in a terminal on the desktop (each has a menu entry).
Typing `save` in a game saves it in `~/.local/share/zork`, each
player's own.

Frotz plays them, and also Infocom's other games and the many written
since for the same Z-machine. For those, copy in the story file (such
as `ZORK1.DAT`, or a `.z3`, `.z5` or `.z8` file) and start it with
Frotz:

```
frotz story.z5
```

Saving then offers a file named after the story, in the folder you
started Frotz from. Options go in `~/.frotzrc`, as `man frotz`
describes. Frotz will not run as root.

## Curse of War

Curse of War is a real-time strategy game that plays in a console, or in
a terminal on the desktop (its menu entry opens one). Its keys are
listed at the foot of the screen.

On the console the map is 19 tiles wide, so that it fits; a terminal
with room for more gets the full 21. `-W` and `-H` choose other sizes,
and `curseofwar -h` lists the other options. Normal speed and slower
run as they should; the faster speeds are limited by the CPU, and
Fastest runs at about a quarter of its rate.

## Solitaire

Klondike, FreeCell, Spider and Pyramid, played with the mouse or the
keyboard. Each has a menu entry on the desktop.

F1 shows a game's rules, F2 deals a new one, Ctrl+Z takes back a move and
Ctrl+Q quits. The Game menu has each game's own choices: how many cards
Klondike draws and how many decks it uses, Spider's one, two or four suits,
and FreeCell's double game.

Settings are in `~/.local/share/solitaire-sdl`.

## Command & Conquer and Red Alert

Command & Conquer (Tiberian Dawn) and Red Alert, played by Vanilla
Conquer; the packages and commands are `vanillatd` and `vanillara`, its
names for them. EA made both games freeware. Download
`vanilla-conquer-data-installer-td-freeware.zip` for Command & Conquer,
or `vanilla-conquer-data-installer-ra-freeware.zip` for Red Alert, from
[CNCData](https://github.com/OmniBlade/CNCData/releases) on your PC and
unzip it. The `vanillatd` or `vanillara` folder in it goes in
`~/.local/share/games`, so make that folder on Skink Max:

```
mkdir -p ~/.local/share/games
```

then copy it over the network, from your PC:

```
scp -r vanillatd ann@192.168.1.254:.local/share/games/
scp -r vanillara ann@192.168.1.254:.local/share/games/
```

Each game is about 940 MB, most of it the two discs' movies, so each takes
about an hour; the card's drive hasn't room for them.

Play them with the mouse, as on the PC. With a pad: the left stick or the
d-pad moves the pointer and the right stick scrolls the map; A clicks,
B right-clicks, X and Y are the G and F keys, LB is Ctrl and RB is Alt,
Back is Esc and Start is Enter. Exit Game in the main menu quits.

Their music, sound and speech are on the Gravis Ultrasound. Missions
run at their full speed at the default game speed, and the movies at
their full 15 frames a second.

Settings and saved games are in `~/.config/vanilla-conquer/vanillatd`
and `~/.config/vanilla-conquer/vanillara`.

## ScummVM

ScummVM plays the classic point-and-click adventure games. Eleven that
their makers released as freeware are packaged, each on its own:

| Game                                | Package                      |
| ----------------------------------- | ---------------------------- |
| Beneath a Steel Sky                 | `beneath-a-steel-sky`        |
| Flight of the Amazon Queen          | `flight-of-the-amazon-queen` |
| Lure of the Temptress               | `lure-of-the-temptress`      |
| Drascula: The Vampire Strikes Back  | `drascula`                   |
| DreamWeb                            | `dreamweb`                   |
| Nippon Safes, Inc.                  | `nippon-safes`               |
| Sołtys                              | `soltys`                     |
| Sfinx                               | `sfinx`                      |
| The Griffon Legend                  | `griffon-legend`             |
| God of Thunder                      | `god-of-thunder`             |
| Mystery House                       | `mystery-house`              |

Installing one installs ScummVM too, and downloads the game from
[scummvm.org](https://www.scummvm.org/games/):

```
doas apk add beneath-a-steel-sky
```

Each game has a menu entry, and appears in ScummVM's own list the next
time `scummvm` starts; removing its package takes it off the list. If a
download failed, `doas apk fix` with the game's package tries again.

ScummVM and its games take a while to start; once running, they play at
full speed, with AdLib music on the OPL3 and speech and sound effects on
the Sound Blaster. Ctrl+F5 opens ScummVM's menu in any game, to save,
load or quit.

For a game you own, click Add Game in ScummVM's list and pick the folder
you copied its files into. Settings are in `~/.config/scummvm`, saved
games in `~/.local/share/scummvm/saves`.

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

Removing `opentyrian`, `abuse`, `cavestory`, `hexen`, `sw` or one of
ScummVM's games leaves the downloaded files behind. To remove them as
well:

```
doas rm -r /usr/share/games/tyrian
doas rm -r /usr/share/games/abuse/sfx /usr/share/games/abuse/music
doas rm -r /usr/share/games/cavestory
doas rm -r /usr/share/games/hexen
doas rm -r /usr/share/games/jfsw
```

For one of ScummVM's games, its folder is named after its package:

```
doas rm -r /usr/share/games/beneath-a-steel-sky
```
