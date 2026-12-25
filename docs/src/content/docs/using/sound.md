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

`kew` plays recordings, modules and AdLib music, `adplay` plays AdLib
music from the command line, and the OPL3 plays MIDI files: see
[Playing music](/skinkmax-os/using/music/).

## Checking the speakers

To play a WAV file, or check both speakers:

```
aplay sound.wav
speaker-test -c 2 -t wav
```

`speaker-test` says "front left" and "front right" in turn; Ctrl+C stops
it.

## One program at a time

Sampled sound, the OPL3 and the GUS are each used by one program at a
time. If one says the sound is busy, quit the other first: a game or a
player left running on another console, for example.

## Users

Users made by the first boot or by skinkmax-config can use sound. Others
need the `audio` group: see [Users](/skinkmax-os/using/settings/#users).
