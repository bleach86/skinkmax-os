# Sound

48 kHz, stereo, 16-bit signed, out through MiSTer's audio. Frames go into
a FIFO of 2,048 (43 ms) in block RAM, which plays exactly 48,000 frames a
second, counted out from the 70 MHz clock. Stopped, or run dry, it plays
silence. The frames come either from the CPU, two to a 64-bit write, or
by DMA from a ring in RAM, a 64-byte line (16 frames) at a time.

With DMA, the device fetches lines in turn round the ring while it plays
and the FIFO is short of DDEPTH, so it never runs far ahead of what has
played. Each time it passes the end of a period, it sets a status bit,
which can interrupt.

| Offset | Register | Contents                                                           |
| ------ | -------- | ------------------------------------------------------------------ |
| 0x00   | DATA     | two frames, left and right each; dropped if the FIFO is full       |
| 0x08   | STATUS   | pairs of frames waiting; it ran dry while playing                  |
| 0x10   | CONTROL  | play (stopping empties it); interrupt                              |
| 0x18   | MARK     | the interrupt comes while no more than this many pairs are waiting |
| 0x20   | PLAYED   | frames played since it started                                     |
| 0x28   | DBASE    | the ring's physical address, 64-byte aligned                       |
| 0x30   | DSIZE    | the ring's size in bytes, a multiple of 64                         |
| 0x38   | DPERIOD  | a period in bytes, a multiple of 64                                |
| 0x40   | DPOS     | where in the ring the next line comes from                         |
| 0x48   | DDEPTH   | how many pairs of frames DMA keeps in the FIFO                     |

CONTROL's bits: play (stopping empties the FIFO and starts DMA again at the
ring's start), interrupt at MARK, DMA, and interrupt at a period's end.

The ALSA driver gives the device its ALSA buffer as the ring
(`SNDRV_DMA_TYPE_NONCOHERENT`), and the period interrupt reports each
period played. The stream's position is DPOS. The stream declares
`SNDRV_PCM_INFO_EXPLICIT_SYNC`, so ALSA cleans what a program writes out of
the data cache; without it, a ring small enough to stay in the cache
played stale RAM, as crackle. Measured on the board: 48 kHz exact, about
2% of the CPU.

**The OPL3** at 0x1000_A000 is Yamaha's YMF262 FM synthesiser, as
gtaylormb's `opl3_fpga` (LGPL-3.0). It runs from its own 12.727 MHz clock
and makes a stereo sample at 49.716 kHz, as the real chip does, and its
samples are added to the sound's. The chip's four ports are the page's
first four bytes, as an ISA card has them at 0x388: the address and data of
bank 0, and of bank 1; reading the first gives the status. Its timers and
their interrupt (the PLIC's source 8) are there. Writes go into a FIFO of
64, and the bus holds a write while it's full, so a program needs no
delays between writes. At +0x8, a read-only register counts samples
clipped at 16 bits, in the chip's own sum and where it's added to the
sound. Linux's driver, `skinkmax_opl3`, gives two ways in, one at a time:
ALSA's OPL3 library, as for any OPL3 card (its FM hwdep device, and a
synth port for MIDI), and `/dev/opl3`, the page itself, which a program
maps and works as it would an ISA card's ports. Doom's and Duke Nukem 3D's
music plays on it. ALSA's OPL3 timers read the status by port I/O, so
they aren't set up; a program on `/dev/opl3` reads the status itself.
