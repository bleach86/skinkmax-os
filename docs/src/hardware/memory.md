# Memory

## Main RAM: the DDR3

The DE10-Nano's 1 GB of DDR3 is split between the ARM and the FPGA. On the
MiSTer the ARM's Linux is started with `mem=511M memmap=513M$511M`, so it owns
0x00000000–0x1FEFFFFF. The FPGA side owns 0x1FF00000–0x3FFFFFFF:

| Range                 | Size     | Use                                                       |
| --------------------- | -------- | --------------------------------------------------------- |
| 0x1FF00000–0x1FFFFFFF | 1 MB     | left alone                                                |
| 0x20000000–0x217FFFFF | 24 MB    | MiSTer's scaler, three 8 MB frames (`sys_top.v`, `ascal`) |
| 0x21800000–0x2FFFFFFF | ≈ 232 MB | free as far as the framework goes; to be confirmed        |
| 0x30000000–0x3FFFFFFF | 256 MB   | where cores put their DDR3 data (PSX, N64)                |

The machine starts with the 256 MB at 0x30000000 as its main RAM. It may grow
to about 480 MB if the range below turns out to be free. Going past 512 MB
would mean changing the ARM's `mem=`, which every core would feel and which
breaks the self-contained rule, so it's off the table.

The core reaches the DDR3 through MiSTer's `DDRAM_*` port, 64 bits wide.

**Latency, measured in bring-up step 1.** The DDR3 sits behind the ARM's
memory controller. On the hardware, at 70 MHz:

| Measure                  | Result                    |
| ------------------------ | ------------------------- |
| Cache hit                | 3 cycles                  |
| Cache miss to the DDR3   | 28.7 cycles, about 410 ns |
| Read, 64 MB straight     | 104.7 MB/s                |
| Write, 64 MB straight    | 130.3 MB/s                |
| CoreMark (validated run) | 160.9, 2.30 per MHz       |

CoreMark is 70% of the 229 projected from simulation with memory that never
waits. Cutting the miss cost is an open item.

## Caches

VexiiRiscv's caches default to 4 KB each (64 sets, 1 way). Skink Max has 32
KB each for instructions and data, 8 ways, with 64-byte lines. VexiiRiscv
indexes its caches with the address before translation, of which only the
offset in a 4 KB page is known, so a way can be at most 4 KB, and a bigger
cache needs more ways.

Going from 16 KB in 4 ways to 32 KB in 8, measured on the board from
power-up to `/sbin/init`: instruction refills fell 40% (289,366 to
174,792), data refills from 492,080 to 426,597, and the kernel reached
`/sbin/init` in 1.418 s instead of 1.469 s.

The devices reach RAM by DMA without looking in the cache. Linux keeps it
out of their way with Zicbom: `cbo.clean` before a device reads RAM, and
`cbo.inval` after one writes it. VexiiRiscv's `cbo.flush` only cleans, but
Linux's streaming DMA doesn't use it.

## Video memory: the SDRAM

The 128 MB SDRAM board holds the framebuffer, so scanout doesn't compete with
the CPU for the DDR3.

- **The board:** two 64 MB chips (Alliance AS4C32M16SB). The board has one
  chip select, inverted for the second chip, so it works as the top address
  bit.
- **The controller:** its own clock, 116.67 MHz, with CAS latency 3. Each
  access opens a row, reads or writes, and closes it again. Scanout reads runs
  of up to 64 words. When the CPU and scanout both wait, they take turns.
- **The CPU's view:** 0x6000_0000 to 0x67FF_FFFF, uncached. A write is
  answered as soon as it's queued, and writes land in order. A read waits for
  its data and sees every write before it. A write to the video registers
  waits until every earlier SDRAM write has landed, so a frame drawn and then
  shown is complete when it's shown.
