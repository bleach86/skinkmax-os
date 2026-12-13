---
title: "Sound"
---

Two devices, mixed into the MiSTer's audio output: the sound device,
which plays samples, and the OPL3.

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
write the chip's ports.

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

Writes go into a FIFO of 64; while it's full, the store waits. So no
delays are needed between writes, as they are on the real chip. Clear the
timer interrupt through bank 0 register 4, as on the real chip. A reset
resets the chip. The clip counters count from power-up and wrap.
