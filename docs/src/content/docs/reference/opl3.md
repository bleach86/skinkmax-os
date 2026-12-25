---
title: "The OPL3"
---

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
in [its page](/skinkmax-os/reference/sound-blaster/).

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

## libopl3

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
