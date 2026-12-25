---
title: "The Sound Blaster 16"
---

ao486's Sound Blaster 16, from MiSTer: its DSP (version 4.05) and mixer,
and the two 8237 DMA controllers a PC has for it. It plays 8- or 16-bit
samples, mono or stereo, at 4,000 to 48,000 Hz. The core brings them to
the MiSTer's 48 kHz in a straight line from sample to sample, and plays
48,000 Hz sample for sample. From the 20261220 core on, it also
[records](#recording) the OPL3 and the GUS.

**Base:** 0x1000_C000. **Interrupt:** PLIC source 10. **Linux:**
`skinkmax_sb` (`skinkmax,sb16`), from kernel 6.18.68-r2 on, which hands the
card to ALSA's own SB16 driver. ALSA sees an ALS100, the SB16 clone that
goes to 48 kHz.

The page is ISA port space, 0x000 to 0xFFF, a byte a port:

| Offset | What |
| ------ | ---- |
| 0x000–0x00F | the 8-bit DMA controller; channel 1 is there |
| 0x083, 0x08B | the page registers of channels 1 and 5 |
| 0x0C0–0x0DF | the 16-bit DMA controller; channel 5 is there |
| 0x220–0x223, 0x228–0x229, 0x388–0x38B | [the OPL3](/skinkmax-os/reference/opl3/)'s ports, the same chip as at its own page |
| 0x224, 0x225 | the mixer's register address and data |
| 0x226 | DSP reset: write 1, then 0; 0xAA can then be read |
| 0x22A | DSP read data |
| 0x22C | DSP commands and their data; reads 0x7F, as it's never busy |
| 0x22E | bit 7: there's data to read. Reading it clears the 8-bit interrupt |
| 0x22F | reading it clears the 16-bit interrupt |

Any other port reads 0xFF and ignores writes. The page takes 8-bit
accesses only; other widths fault.

## The DSP's commands

| Command | What |
| ------- | ---- |
| 0x41, 0x42 | the rate in Hz, high byte first. 10,000 after a reset; above 48,000 plays at 48,000 |
| 0xB0–0xB7 | play 16-bit samples, by DMA channel 5 |
| 0xB8–0xBF | record 16-bit samples, by DMA channel 5 |
| 0xC0–0xC7 | play 8-bit samples, by DMA channel 1 |
| 0xC8–0xCF | record 8-bit samples, by DMA channel 1 |
| 0xD5, 0xD0 | pause: 16-bit, 8-bit |
| 0xD6, 0xD4 | go on: 16-bit, 8-bit |
| 0xD9, 0xDA | stop auto-init at the end of this block: 16-bit, 8-bit |
| 0x47, 0x45 | go on with auto-init: 16-bit, 8-bit |
| 0xE1 | the version: 4, then 5 |

The play and record commands take three more bytes: the mode (bit 5
stereo, bit 4 signed), then the block's samples less one, low byte first,
counting left and right apart. Bit 2 of the command is auto-init, which
goes on block after block with an interrupt at each one's end; without it
the card stops after one block.

These are the SB16's own commands. Those of older Sound Blasters (0x10,
0x14, 0x1C, the time constant and ADPCM) take their bytes and do nothing.

## Recording

The card records its input mixer: the OPL3 and the GUS, as the mixer's
registers 0x3D and 0x3E let them in. The DSP's own sound can't be
recorded. A mono recording is the left side alone.

It can play and record at once, one in 16 bits and the other in 8, as each
has its own DMA channel. Both go at the one rate set by 0x41 or 0x42. At
48,000 Hz, or a whole fraction of it, the samples recorded are evenly
spaced; at other rates each is taken on a tick of the 48 kHz clock, so
their spacing varies a little.

Linux plays in 16 bits and records in 8, signed or not, so both can run
at once. That needs kernel 6.18.68-r3 or later. On cores before 20261220
opening the card to record fails with `ENODEV`. `libasound` programs can
ask first: the control `Line Capture Route` is on only where the card
records.

## DMA

The DMA controllers are programmed as a PC's are. Their 24-bit addresses
start at 0x9C00_0000, so they reach the last 8 MB of RAM, from there to
0x9C7F_FFFF. Linux keeps 512 KB at 0x9C00_0000 for them. Clean a buffer's
lines from the cache before the card reads it, and invalidate them before
reading what it recorded: see
[DMA and the caches](/skinkmax-os/reference/machine/#dma-and-the-caches).

## The mixer

Each sound goes through its own volume, then all through Master. A volume
is bits 7–3 of its register: 31 is 0 dB, and each step down is 2 dB.

| Register | What |
| -------- | ---- |
| 0x00 | a write resets the mixer |
| 0x30, 0x31 | Master, left and right |
| 0x32, 0x33 | Voice, the DSP |
| 0x34, 0x35 | MIDI, the OPL3 |
| 0x38, 0x39 | Line, the GUS |
| 0x3C | bit 4 lets the line input's left through, bit 3 its right |
| 0x3D, 0x3E | what the left and right sides of a recording take: bit 6 MIDI's left, bit 5 its right, bit 4 Line's left, bit 3 its right |
| 0x81 | the DMA channels, read only: 0x22 |
| 0x82 | bit 0: the 8-bit interrupt. Bit 1: the 16-bit one |

At reset every volume is 0 dB and the line input is let through, where a
real card starts lower. A recording takes each sound after its own volume
and before Master, and at reset takes the line input alone, each side to
its own. Linux sets it to take the OPL3 too. The CT1745's other registers read 0, except 0x80,
whose IRQ setting changes nothing: the interrupt is always the PLIC's
source 10.

## Whether the card is there

Cores before 20261219 had another sound device, at 0x1000_6000, and no
Sound Blaster: an access to its page faults there. Read the 64-bit word
at 0x1000_6008 first. Bits 63–56 are 0 on those cores and 1 or more on
ones with the Sound Blaster.
The rest of that page reads 0 and ignores writes.

To tell whether it records, write 0x50 to the mixer's register 0x3D and
read it back. It reads 0 on the 20261219 core, which can't.
