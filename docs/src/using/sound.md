# Sound

Skink Max has two sound devices, both through the MiSTer's own audio out:

- **The sound card:** 48 kHz stereo, 16-bit, played by DMA. ALSA drives
  it, so anything that plays through ALSA works.
- **The OPL3:** Yamaha's YMF262 FM synthesiser, the chip on Sound Blaster
  cards, rebuilt in the FPGA. Its sound is mixed into the sound card's.

Users need to be in the `audio` group for both (see
[Add User](skinkmax-config.md#add-user)).

## Playing sound

`alsa-utils` is installed:

```
speaker-test -c 2 -t wav
aplay sound.wav
alsamixer
```

## The OPL3

Programs reach it two ways:

- **Through ALSA's OPL3 support**, as on a PC with an OPL3 card: its MIDI
  synth port, and the FM device. `sbiload` (in `alsa-tools`) loads
  instruments into it:

  ```
  doas apk add alsa-tools
  sbiload -4 std.o3 drums.o3
  ```

  It finds the OPL3 by itself, and the instrument files, General MIDI's
  sounds as four-operator OPL3 voices, are in `/usr/share/sounds/opl3`.
  After that, MIDI sent to the OPL3's synth port (`aplaymidi -l` lists
  it) plays on the chip.

- **Through `/dev/opl3`**, the chip's four ports, which a program maps and
  writes as it would an ISA card's ports at 0x388. Doom and Duke Nukem 3D
  play their music this way.

The two can't be used at once.
