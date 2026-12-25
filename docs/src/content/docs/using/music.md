---
title: "Playing music"
---

Skink Max plays recordings through the Sound Blaster, modules on the
Gravis Ultrasound and AdLib music on the OPL3: see [Sound](/skinkmax-os/using/sound/)
for the cards and the volume.

## kew

`kew` is a music player for the console:

```
doas apk add kew
mkdir -p ~/Music
```

![kew playing a Fasttracker 2 module on the GUS, its spectrum below the song's name](../../../assets/kew.png)

Copy your music into `~/Music` (see [Moving files](/skinkmax-os/using/files/)),
in folders if you like, and start `kew`. If your music is somewhere else,
tell it once with `kew path /path/to/music`.

| Key                | What it does                               |
| ------------------ | ------------------------------------------ |
| Enter              | opens a folder; adds a song to the playlist, or takes it off |
| Space              | plays and pauses                           |
| Left, Right        | the song before, the next song             |
| A, D               | go back and forward in the song            |
| `+`, `-`           | the volume                                 |
| F2, F3, F4, F5     | the playlist, the library, the song playing, search |
| R, S               | repeat, shuffle                            |
| U                  | looks for new music in the folder          |
| F6                 | all the keys                               |
| Esc                | quits                                      |

`kew name` starts with the folder or song that matches. `man kew` has the
rest.

It plays:

- **Recordings:** FLAC, MP3, AAC and M4A, Ogg Vorbis, Opus, WebM and
  WAV.
- **Modules, on the GUS:** MOD, S3M, XM, IT, MTM, 669, ULT, FAR, OKT and
  the others MikMod knows. The card mixes them itself, so they take little
  of the CPU.
- **AdLib music, on the OPL3:** the formats of [AdLib music](#adlib-music-on-the-opl3)
  below, and VGM and VGZ recordings of OPL2 and OPL3 chips.

For modules and AdLib music, `kew` gets its spectrum by having the Sound
Blaster record the chips. That needs a core from 20261220 on; with an
older one those songs play without a spectrum. Album covers show over SSH
and on the desktop, not on the console.

## MIDI on the OPL3

To play MIDI files on the OPL3, load its instruments, then send it the
file:

```
doas apk add alsa-tools
sbiload -4 std.o3 drums.o3
aplaymidi -l
aplaymidi -p 17:0 song.mid
```

`sbiload` loads General MIDI's instruments into the chip; it has to be
run again after each boot. `aplaymidi -l` lists the MIDI ports: use the
OPL3's port number in place of `17:0`.

## AdLib music on the OPL3

`adplay` plays the music files of DOS games and trackers on the OPL3
itself, as an AdLib or Sound Blaster card played them: RAD, HSC, DRO,
IMF, KSM, ROL, CMF, S3M's AdLib instruments and many more ([AdPlug's
site](https://adplug.github.io/) lists them all). `kew` plays them too;
`adplay` is for playing one from the command line.

```
doas apk add adplay
adplay song.rad
```

A song loops until Ctrl+C; `-o` plays it once. Some formats need a file
from their game next to the song: Ken's Labyrinth's KSM songs need its
`insts.dat`, ROL and AdLib MUS songs a `.bnk` instrument bank
(`standard.bnk`, or one with the song's name), Sierra's SCI songs the
game's `patch.003`.
