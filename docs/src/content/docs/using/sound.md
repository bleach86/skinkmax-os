---
title: "Sound"
---

Sound comes out wherever the MiSTer's sound goes: HDMI, or the I/O
board's audio jack. Skink Max has the two sound cards of a well-equipped
1990s PC, rebuilt in the FPGA:

- **A Sound Blaster 16.** Programs that play sound on Linux (through
  ALSA) play through it, at any rate from 4 to 48 kHz. Its FM synthesiser,
  a Yamaha **OPL3**, plays AdLib music, MIDI files and the music of
  games written for an AdLib.
- **A Gravis Ultrasound**, the **GUS**, which plays 32 voices of samples
  from its own memory, for the games and music written for it. It's heard
  through the Sound Blaster's line input.

All of them can sound at once.

## Volume

```
alsamixer
```

The left and right arrows pick a control, up and down change it, M mutes
those that can be, and Esc leaves.

| Control  | What it sets             |
| -------- | ------------------------ |
| `Master` | everything               |
| `PCM`    | programs' sampled sound  |
| `Synth`  | the OPL3                 |
| `Line`   | the GUS                  |

The card's other controls, such as Bass, CD and Mic, do nothing here.
Every volume is full again after a restart.

## Playing music

`kew` is a music player for the console:

```
doas apk add kew
mkdir -p ~/Music
```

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

To play a WAV file from a script, or check both speakers:

```
aplay sound.wav
speaker-test -c 2 -t wav
```

`speaker-test` says "front left" and "front right" in turn; Ctrl+C stops
it.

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

## One program at a time

Sampled sound, the OPL3 and the GUS are each used by one program at a
time. If one says the sound is busy, quit the other first: a game or a
player left running on another console, for example.

## Users

Users made by the first boot or by skinkmax-config can use sound. Others
need the `audio` group: see [Users](/skinkmax-os/using/settings/#users).
