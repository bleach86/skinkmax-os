---
title: "Sound"
---

Skink Max has three sound chips. This page lists them, and the two
libraries that use more than one of them.

## The cards

A Sound Blaster 16 with its OPL3, and a Gravis Ultrasound on its line
input. The Sound Blaster's mixer sums them into the MiSTer's audio output.

| Card | Base | PLIC source | Linux | Its library |
| ---- | ---- | --------- | ----- | ----------- |
| [the Sound Blaster 16](/skinkmax-os/reference/sound-blaster/) | 0x1000_C000 | 10 | ALSA | `libasound` |
| [the OPL3](/skinkmax-os/reference/opl3/) | 0x1000_A000 | 8 | ALSA's OPL3 synthesiser, `/dev/opl3` | [libopl3](/skinkmax-os/reference/opl3/#libopl3) |
| [the GUS](/skinkmax-os/reference/gus/) | 0x1000_B000 | 9 | `/dev/gus` | [libgus](/skinkmax-os/reference/gus/#libgus), [MikMod](/skinkmax-os/reference/gus/#mikmod) |

A program of your own that only needs to mix sound effects has a simpler
mixer in [libskinkmax](/skinkmax-os/reference/libskinkmax/#sound).

## jfaudiolib

`jfaudiolib` is the Apogee Sound System: Jonathon Fowler's port of it,
with Skink Max's drivers. Duke Nukem 3D, Shadow Warrior, Rise of the
Triad, Abuse and xu4 use it.

```sh
doas apk add jfaudiolib-devel
```

| | |
| --- | --- |
| Headers | `/usr/include/jfaudiolib` |
| Flags | `pkg-config jfaudiolib` |
| Sound effects | `FX_Init`, `FX_PlayAuto3D` and the rest, from `fx_man.h` |
| Music | `MUSIC_Init`, `MUSIC_PlaySong` and the rest, from `music.h` |

The interface is the sound system's own. Pick the card with a constant
from `sndcards.h`:

| Card | Pass it to | What plays |
| ------------------- | --- | ---- |
| `ASS_AutoDetect` | `FX_Init` | the sound effects on the GUS. Each is a voice of the card's, and the card mixes them. Without the GUS, as `ASS_ALSA` |
| `ASS_ALSA` | `FX_Init` | the sound effects, mixed by the CPU (the sound system's multivoc), through ALSA |
| `ASS_OPL3` | `MUSIC_Init` | MIDI music on the OPL3, played by Apogee's AL_MIDI with the General MIDI instruments of Rise of the Triad's source release |

With `ASS_ALSA`, give `FX_Init` the effects' own rate. The Sound Blaster
plays it, and nothing is resampled.

## libchipplay

`libchipplay` plays music files on the chips. `kew` uses it.

| Chip | Plays | Through |
| --- | --- | --- |
| the GUS | modules | MikMod |
| the OPL3 | AdLib music, and OPL2 and OPL3 VGM recordings | AdPlug |

```sh
doas apk add libchipplay-devel
```

Include `<chipplay.h>` and link with `-lchipplay`.

- `kind` is the chip: `CHIP_GUS` or `CHIP_OPL`.
- Calls that can fail put the reason in `err`.

| Call | What it does |
| ---- | ---- |
| `chip_kind(path)` | the chip that plays a file, from its name and contents. 0 if neither does |
| `chip_info(kind, path, &length_ms, &title, &author)` | its length, title and author, without the chip. `CHIP_LENGTH_NONE` for a song that never ends |
| `chip_free(kind, err, n)` | whether the chip can be had now |
| `chip_start(kind, path, &song, err, n)` | opens the chip if need be, and plays the file |
| `chip_pause(kind, paused)` | pauses or resumes |
| `chip_volume(kind, percent)` | sets the volume |
| `chip_done(kind, length_ms, elapsed_ms)` | whether the song is over, or has gone on far past its length |
| `chip_stop(kind)` | stops the song |
| `chip_close(kind)` | stops the song and gives the chip back |
