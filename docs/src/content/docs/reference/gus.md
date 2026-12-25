---
title: "The GUS"
---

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

## /dev/gus

One program at a time; another open fails with `EBUSY`. Opening and
closing it hold the chip in reset with its IRQ off.

| Call | What |
| ---- | ---- |
| `mmap`, shared | offset 0: the ports' page. Offset 4096 on: the memory. 4096 + 1 MB from offset 0 maps both |
| `read`, 4 bytes | waits for the IRQ and gives the count so far; `poll` waits for it too |
| `write`, 4 bytes | nonzero lets the IRQ out, zero stops it |

When the IRQ comes, the driver clears the mixer control's bit 3. Clear the
IRQ's cause, then write 1.

## Voice IRQs

A voice with control bit 5 set raises the IRQ at the end of its sample or
loop and sets control bit 7. Handle it in this order:

1. Read the IRQ status (0x246).
2. For each voice with bits 5 and 7 set, write its control with bit 7
   clear, twice, with a few port reads between: one write can be lost.
3. Read register 0x8F until bits 7 and 6 are both set.
4. Write 1 to `/dev/gus`.

If 0x8F is read before bit 7 is cleared, the chip can raise the same
voice's IRQ again.

## Loops

The chip plays between samples by blending each with the next one in
memory. A looped voice goes back by its end less its start once it reaches
the end, so the sample at the end address is never played, but the one
before it is blended with it. Make it a copy of the loop's first sample,
or the loop clicks each time round.

## libgus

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

## MikMod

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
