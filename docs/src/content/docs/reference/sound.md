---
title: "Sound"
---

A Sound Blaster 16 with its OPL3, and a Gravis Ultrasound on its line
input, summed by the Sound Blaster's mixer into the MiSTer's audio
output.

## The Sound Blaster 16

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
| 0x220–0x223, 0x228–0x229, 0x388–0x38B | [the OPL3](#the-opl3)'s ports, the same chip as at its own page |
| 0x224, 0x225 | the mixer's register address and data |
| 0x226 | DSP reset: write 1, then 0; 0xAA can then be read |
| 0x22A | DSP read data |
| 0x22C | DSP commands and their data; reads 0x7F, as it's never busy |
| 0x22E | bit 7: there's data to read. Reading it clears the 8-bit interrupt |
| 0x22F | reading it clears the 16-bit interrupt |

Any other port reads 0xFF and ignores writes. The page takes 8-bit
accesses only; other widths fault.

### The DSP's commands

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

### Recording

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

### DMA

The DMA controllers are programmed as a PC's are. Their 24-bit addresses
start at 0x9C00_0000, so they reach the last 8 MB of RAM, from there to
0x9C7F_FFFF. Linux keeps 512 KB at 0x9C00_0000 for them. Clean a buffer's
lines from the cache before the card reads it, and invalidate them before
reading what it recorded: see
[DMA and the caches](/skinkmax-os/reference/machine/#dma-and-the-caches).

### The mixer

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

### Whether the card is there

Cores before 20261219 had another sound device, at 0x1000_6000, and no
Sound Blaster: an access to its page faults there. Read the 64-bit word
at 0x1000_6008 first. Bits 63–56 are 0 on those cores and 1 or more on
ones with the Sound Blaster.
The rest of that page reads 0 and ignores writes.

To tell whether it records, write 0x50 to the mixer's register 0x3D and
read it back. It reads 0 on the 20261219 core, which can't.

## The OPL3

Yamaha's YMF262 FM synthesiser, rebuilt in the FPGA (Greg Taylor's
[opl3_fpga](https://github.com/gtaylormb/opl3_fpga)). It runs at the real
chip's rate, 49.716 kHz. It's the Sound Blaster's FM, heard through the
mixer's MIDI volume.

**Base:** 0x1000_A000. **Interrupt:** PLIC source 8, from the chip's
timers. **Linux:** `skinkmax_sb` gives the card ALSA's OPL3 synthesiser,
and `/dev/opl3` is this page, for programs that write the chip's ports,
through [libopl3](#libopl3).

The chip's four ports are the page's first four bytes, as an ISA card has
them at 0x388. They're also at the Sound Blaster's and the AdLib's ports,
in [its page](#the-sound-blaster-16).

| Offset | Read | Write |
| ------ | ---- | ----- |
| 0x0 | status: bit 7 IRQ, bit 6 timer 1, bit 5 timer 2 | bank 0 register address |
| 0x1 | 0xFF | data |
| 0x2 | 0xFF | bank 1 register address |
| 0x3 | 0xFF | data |
| 0x8 | 64-bit: bits 31–0 samples clipped in the chip's own mix; bits 63–32 samples clipped where the mixer sums the Sound Blaster, the OPL3 and the GUS | |

The ports take 8-bit accesses only. Other offsets and widths fault.

Writes go into a FIFO of 64; while it's full, the store waits, so no write
is lost however fast they come. They reach the chip much sooner than on a
card, though, where each port access took at least 240 ns (two cycles of
the 8.33 MHz ISA bus). The chip reads a voice's key bit once a sample,
every 20.1 µs, so a key-off and the next key-on closer together than that
are never seen, and the note doesn't start again. Programs written for a
card depend on their delays: keep them, timing each port read the
original made as one ISA access. Clear the
timer interrupt through bank 0 register 4, as on the real chip. A reset
resets the chip. The clip counters count from power-up and wrap.

### libopl3

`libopl3` writes the chip's ports with a card's timing. The games that
play music on the OPL3 use it, and so do jfaudiolib, libchipplay and
AdPlug.

```
doas apk add libopl3-devel
```

Include `<libopl3.h>` and link with `-lopl3`.

| Call | What |
| ---- | ---- |
| `opl3_open()` | maps `/dev/opl3`: 0, or -1 with `errno` set; `EBUSY` while another program has the chip |
| `opl3_close()` | unmaps it; the kernel resets the chip |
| `opl3_in(port)`, `opl3_out(port, value)` | port 0 to 3, taking one ISA access's time, 240 ns |
| `opl3_wait(n)` | n accesses' time: a status port read the original made |
| `opl3_write(reg, value, addr_wait, data_wait)` | register `reg` (0x100 up for bank 1): the address, `addr_wait` accesses, the data, `data_wait` accesses, under the lock |
| `opl3_lock()`, `opl3_unlock()` | the lock `opl3_write` takes; recursive. Take it around `opl3_out` writes when more than one thread writes |

Give `opl3_write` the waits the original program had after each port
write. id's games read the status port 6 times after the address and 35
after the data: `opl3_write(reg, value, 6, 35)`. AdLib's documentation
gives 3.3 µs and 23 µs from each write, which is 13 and 95.

When the program exits or is killed, the kernel resets the chip. No
cleanup is needed.

## The GUS

The Gravis Ultrasound's GF1 chip, rebuilt in the FPGA (nukeykt's
[LPC-GUS](https://github.com/nukeykt/LPC-GUS)): 32 voices playing 8- or
16-bit samples from the card's own 1 MB of memory. It's heard through the
Sound Blaster's line input, as a GUS cabled to one was.

**Base:** 0x1000_B000. **Memory:** 0x67F0_0000, 1 MB. **Interrupt:** PLIC
source 9. **Linux:** `skinkmax_gus` (`skinkmax,gus`), which gives
`/dev/gus`.

The registers are the GF1's, as in Gravis's UltraSound SDK. The ports are
bytes of the page, as an ISA card has them at 0x240 and 0x340:

| Offset | Port  | What |
| ------ | ----- | ---- |
| 0x00 | 0x240 | mixer control, write only: bit 3 lets the IRQ out; the other bits do nothing |
| 0x06 | 0x246 | IRQ status |
| 0x08 | 0x248 | timer control |
| 0x09 | 0x249 | timer data |
| 0x0A, 0x0C, 0x0E | 0x24A, 0x24C, 0x24E | the GF1's registers at those ports |
| 0x12 | 0x342 | voice select |
| 0x13 | 0x343 | register select |
| 0x14 | 0x344 | data, low byte; reads of the 8-bit registers 0x41, 0x45 and 0x4C |
| 0x15 | 0x345 | data, high byte, or an 8-bit register |
| 0x17 | 0x347 | memory: the byte at the address in registers 0x43 and 0x44 |

The ports take 8-bit accesses only. Other offsets fault.

The chip runs at 9.8784 MHz: with 14 voices it plays at 44.1 kHz. It
starts held in reset. To start it, write register 0x4C three times: 0,
then 1, then 3 (DAC on) or 7 (DAC and IRQs on).

The chip has no DMA. Load samples through port 0x347, or write them to the
memory at 0x67F0_0000, where byte n is the chip's address n. The chip
sees what's written there once it's started: write samples while it's held
in reset, or reset and start it afterwards.

### /dev/gus

One program at a time; another open fails with `EBUSY`. Opening and
closing it hold the chip in reset with its IRQ off.

| Call | What |
| ---- | ---- |
| `mmap`, shared | offset 0: the ports' page. Offset 4096 on: the memory. 4096 + 1 MB from offset 0 maps both |
| `read`, 4 bytes | waits for the IRQ and gives the count so far; `poll` waits for it too |
| `write`, 4 bytes | nonzero lets the IRQ out, zero stops it |

When the IRQ comes, the driver clears the mixer control's bit 3. Clear the
IRQ's cause, then write 1.

### Voice IRQs

A voice with control bit 5 set raises the IRQ at the end of its sample or
loop and sets control bit 7. Handle it in this order:

1. Read the IRQ status (0x246).
2. For each voice with bits 5 and 7 set, write its control with bit 7
   clear, twice, with a few port reads between: one write can be lost.
3. Read register 0x8F until bits 7 and 6 are both set.
4. Write 1 to `/dev/gus`.

If 0x8F is read before bit 7 is cleared, the chip can raise the same
voice's IRQ again.

### Loops

The chip plays between samples by blending each with the next one in
memory. A looped voice goes back by its end less its start once it reaches
the end, so the sample at the end address is never played, but the one
before it is blended with it. Make it a copy of the loop's first sample,
or the loop clicks each time round.

### libgus

`libgus` is the libGUS interface DOS programs used, on `/dev/gus`: the
`gus_*` calls of MikMod's DOS GUS code (`gus_open`, `gus_reset`,
`gus_memory_alloc`, `gus_do_voice_start` and the rest). The games that
play on the GUS use it.

```
doas apk add libgus-devel
```

Include `<dosgus.h>` and link with `-lgus`. The IRQ is handled in a
thread of libgus's own, which also runs the `gus_timer_callback`
function. Call `__gus_lock()` before using libgus and `__gus_unlock()`
after, where DOS code disabled interrupts. Samples are loaded into the
card's memory as `gus_memory_alloc` instruments. A looping sample raises
no voice IRQ. Its `loop_end` is the end address, so the sample there is
part of `size`: the copy of the loop's first sample (see [Loops](#loops)).

Two more headers are Skink Max's own:

- **`<gusvoice.h>`** drives the voices and the memory directly, for a
  program with a player of its own: `gus_voice_open(voices)`,
  `gus_voice_memory` for the card's memory, `gus_voice_play` and the rest.
- **`<gusspeaker.h>`** plays the PC speaker on a voice, for DOS games that
  beep. `gus_speaker_open()` opens the card for it alone, or
  `gus_speaker_start(voice, program)` puts it on a voice of a card the
  program has already opened; `gus_speaker_tone(hz)` sounds a tone, and 0
  stops it.

### MikMod

Skink Max's `libmikmod` has MikMod's GUS driver, `ultra`, on libgus: the
card's voices play a module's samples from its memory, and the CPU mixes
nothing. Register it with `MikMod_RegisterDriver(&drv_ultra)` before
`MikMod_Init`. Its options, given to `MikMod_Init`:

| Option | What |
| ------ | ---- |
| `voices` | the card's voices, 14 to 32, fixed. Without it, as many as the module needs: 14, at 44.1 kHz, unless it needs more, which play at a lower rate |
| `music` | the voices the module may use, from voice 0 (default 32). The rest are left for the program's own sounds |

For example, `MikMod_Init("voices=14,music=8")` keeps voices 8 to 13 for
sound effects. A module too big for the card's 1 MB is made to fit: its
16-bit samples become 8-bit, then the highest-rate ones are resampled at
half the rate until it does. One that can't fit fails to load.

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
