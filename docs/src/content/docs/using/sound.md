---
title: "Sound"
---

Sound comes out wherever the MiSTer's sound goes: HDMI, or the I/O
board's audio jack. Skink Max has three sound devices, all mixed into it:

- **The sound card:** 48 kHz stereo. Programs that play sound on Linux
  (through ALSA) play through it.
- **The OPL3:** a Yamaha YMF262 FM synthesiser, the chip on Sound Blaster
  cards, rebuilt in the FPGA. The games play their music on it, and it can
  play MIDI files.
- **The GUS:** a Gravis Ultrasound's GF1, which plays 32 voices of samples
  from its own memory, for programs written for it.

## Volume and playing sound

```
alsamixer
```

sets the volume: the arrow keys change it, M mutes, Esc leaves.

```
aplay sound.wav
speaker-test -c 2 -t wav
```

`aplay` plays WAV files; `speaker-test` says "front left" and "front
right" in turn, to check both channels. For MP3s and other formats,
install a player such as `mpg123`.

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

While a game is playing music on the OPL3, MIDI can't use it, and the
other way round.

## Users

Users made by the first boot or by skinkmax-config can use sound. Others
need the `audio` group: see [Users](/skinkmax-os/using/settings/#users).
