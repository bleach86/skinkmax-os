---
title: "Sound"
---

Three devices, mixed into the MiSTer's audio output: the sound device,
which plays samples, the OPL3 and the GUS.

## The sound device

Plays 48 kHz, stereo, 16-bit signed samples, exactly 48,000 frames a
second. Frames go through a FIFO of 2,048 (about 43 ms); stopped, or
empty, it plays silence. Frames come either from the CPU, two at a time,
or by DMA from a ring buffer in RAM.

With DMA, the device fetches 64-byte lines (16 frames) in turn round the
ring while it plays, keeping the FIFO topped up to DDEPTH. Each time it
passes the end of a period, it sets STATUS bit 33, which can interrupt.

**Base:** 0x1000_6000. **Interrupt:** PLIC source 6. **Linux:**
`skinkmax_sound`, an ALSA driver (`skinkmax,sound`).

All registers are 64-bit. Other offsets fault.

| Offset | Register | Contents |
| ------ | -------- | -------- |
| 0x00 | DATA    | write only, 64-bit: two frames, the first in bits 31–0 and the second in bits 63–32, each with left in its low 16 bits and right in its high 16. Dropped if the FIFO is full |
| 0x08 | STATUS  | bits 10–0: pairs of frames waiting (0–1024). Bit 32: ran dry while playing; reading clears it. Bit 33: a period ended; write 1 to clear |
| 0x10 | CONTROL | bit 0 play. Bit 1: interrupt while no more than MARK pairs are waiting. Bit 2 DMA. Bit 3: interrupt when a period ends. Writing play as 0 stops, empties the FIFO and sets PLAYED and DPOS to 0 |
| 0x18 | MARK    | bits 10–0 |
| 0x20 | PLAYED  | read only: frames played since play was set |
| 0x28 | DBASE   | the ring's physical address, 64-byte aligned |
| 0x30 | DSIZE   | the ring's size in bytes, a multiple of 64, at most 1 MB − 64 |
| 0x38 | DPERIOD | a period in bytes, a multiple of 64 |
| 0x40 | DPOS    | read only: the ring offset of the next line DMA fetches |
| 0x48 | DDEPTH  | bits 10–0: DMA fetches a line (8 pairs) while pairs waiting + 8 ≤ DDEPTH |

All are 0 at reset. Clean the ring's lines from the cache before the
device reads them: see [DMA and the caches](/skinkmax-os/reference/machine/#dma-and-the-caches).

## The OPL3

Yamaha's YMF262 FM synthesiser, rebuilt in the FPGA (Greg Taylor's
[opl3_fpga](https://github.com/gtaylormb/opl3_fpga)). It runs at the real
chip's rate, 49.716 kHz, and its output is mixed with the sound device's.

**Base:** 0x1000_A000. **Interrupt:** PLIC source 8, from the chip's
timers. **Linux:** `skinkmax_opl3` (`skinkmax,opl3`), which gives ALSA's
OPL3 synthesiser and `/dev/opl3`, the page itself, for programs that
write the chip's ports, through [libopl3](#libopl3).

The chip's four ports are the page's first four bytes, as an ISA card has
them at 0x388:

| Offset | Read | Write |
| ------ | ---- | ----- |
| 0x0 | status: bit 7 IRQ, bit 6 timer 1, bit 5 timer 2 | bank 0 register address |
| 0x1 | 0xFF | data |
| 0x2 | 0xFF | bank 1 register address |
| 0x3 | 0xFF | data |
| 0x8 | 64-bit: bits 31–0 samples clipped in the chip's own mix; bits 63–32 samples clipped where the OPL3 is added to the sound device | |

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
play music on the OPL3 use it, and so do jfaudiolib and AdPlug.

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
16-bit samples from the card's own 1 MB of memory. Its output is mixed with
the sound device's and the OPL3's.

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
no voice IRQ.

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
half the rate.

## jfaudiolib

`jfaudiolib` is the Apogee Sound System, Jonathon Fowler's port of it,
with Skink Max's drivers. Duke Nukem 3D, Shadow Warrior, Rise of the
Triad, Abuse and xu4 use it.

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
| `ASS_ALSA`, to `FX_Init` | the sound effects mixed by the CPU (the sound system's multivoc), through ALSA |
| `ASS_OPL3`, to `MUSIC_Init` | MIDI music on the OPL3, played by Apogee's AL_MIDI with the General MIDI instruments of Rise of the Triad's source release |
