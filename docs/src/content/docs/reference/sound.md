---
title: "Sound"
---

A Sound Blaster 16 with its OPL3, and a Gravis Ultrasound on its line
input, summed by the Sound Blaster's mixer into the MiSTer's audio
output.

| Card | Base | Interrupt | Linux | Its library |
| ---- | ---- | --------- | ----- | ----------- |
| [the Sound Blaster 16](/skinkmax-os/reference/sound-blaster/) | 0x1000_C000 | 10 | ALSA | `libasound` |
| [the OPL3](/skinkmax-os/reference/opl3/) | 0x1000_A000 | 8 | ALSA's OPL3 synthesiser, `/dev/opl3` | [libopl3](/skinkmax-os/reference/opl3/#libopl3) |
| [the GUS](/skinkmax-os/reference/gus/) | 0x1000_B000 | 9 | `/dev/gus` | [libgus](/skinkmax-os/reference/gus/#libgus), [MikMod](/skinkmax-os/reference/gus/#mikmod) |

The two libraries below use more than one card.

## jfaudiolib

`jfaudiolib` is the Apogee Sound System, Jonathon Fowler's port of it,
with Skink Max's drivers. Duke Nukem 3D, Shadow Warrior, Rise of the
Triad, Abuse and xu4 use it. A program of your own that doesn't need that
interface has a simpler mixer in
[libskinkmax](/skinkmax-os/reference/libskinkmax/#sound).

```
doas apk add jfaudiolib-devel
```

Its headers are in `/usr/include/jfaudiolib`. Get the flags from
`pkg-config jfaudiolib`. The interface is the sound system's own:
`FX_Init`, `FX_PlayAuto3D` and the rest from `fx_man.h`, and `MUSIC_Init`,
`MUSIC_PlaySong` and the rest from `music.h`.

| Card (`sndcards.h`) | What |
| ------------------- | ---- |
| `ASS_AutoDetect`, to `FX_Init` | the sound effects on the GUS: each a voice of the card's, the card mixing them. Without the GUS, as `ASS_ALSA` |
| `ASS_ALSA`, to `FX_Init` | the sound effects mixed by the CPU (the sound system's multivoc), through ALSA. Give `FX_Init` the effects' own rate: the Sound Blaster plays it, and nothing is resampled |
| `ASS_OPL3`, to `MUSIC_Init` | MIDI music on the OPL3, played by Apogee's AL_MIDI with the General MIDI instruments of Rise of the Triad's source release |

## libchipplay

`libchipplay` plays music files on the chips: modules on the GUS, through
MikMod, and AdLib music and OPL2 and OPL3 VGM recordings on the OPL3,
through AdPlug. `kew` uses it.

```
doas apk add libchipplay-devel
```

Include `<chipplay.h>` and link with `-lchipplay`. `kind` is the chip,
`CHIP_GUS` or `CHIP_OPL`; calls that can fail put the reason in `err`.

| Call | What |
| ---- | ---- |
| `chip_kind(path)` | the chip that plays a file, from its name and contents; 0 if neither does |
| `chip_info(kind, path, &length_ms, &title, &author)` | its length, title and author, without the chip. `CHIP_LENGTH_NONE` for a song that never ends |
| `chip_free(kind, err, n)` | whether the chip can be had now |
| `chip_start(kind, path, &song, err, n)` | opens the chip if need be and plays the file |
| `chip_pause(kind, paused)`, `chip_volume(kind, percent)` | as they say |
| `chip_done(kind, length_ms, elapsed_ms)` | whether the song is over, or has gone on far past its length |
| `chip_stop(kind)`, `chip_close(kind)` | stops the song; also gives the chip back |
