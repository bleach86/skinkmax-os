---
title: "The machine"
---

For programmers working below Linux: bare-metal programs, firmware and
drivers. Programs that run on Linux use the devices through their Linux
drivers, named on each device's page, and need none of this.

## The CPU

[VexiiRiscv](https://github.com/SpinalHDL/VexiiRiscv), one hart, 64-bit,
at 70 MHz.

| | |
| --- | --- |
| ISA | RV64IMAFDC, Zicsr, Zifencei, Zicntr |
| Bit manipulation and crypto | Zbb, Zbc, Zbkb, Zbkc, Zkne, Zknd |
| Cache blocks | Zicbom, 64-byte blocks |
| Privilege | machine, supervisor and user modes; Sv39 MMU; Sstc |
| Caches | 32 KB instruction, 32 KB data, 8 ways each, 64-byte lines |
| Prefetch | next-line for instructions, stride (RPT) for data |

Zicbom's `cbo.flush` only cleans the line; it doesn't invalidate it. Use
`cbo.clean` and `cbo.inval`.

The prefetchers can be turned off from machine mode with CSR 0x7FF: bit 0
the instruction prefetcher, bit 1 the data prefetcher.

The CPU starts at 0x8000_0000 in machine mode.

## Memory

| Region      | Size   | Cached | Executable | What                       |
| ----------- | ------ | ------ | ---------- | -------------------------- |
| 0x8000_0000 | 456 MB | yes    | yes        | RAM                        |
| 0x6000_0000 | 128 MB | no     | no         | the SDRAM: video memory and the GUS's |
| 0x1000_0000 | 256 MB | no     | no         | devices, and the [mailbox](/skinkmax-os/reference/mailbox/) |
| 0x0C00_0000 | 64 MB  | no     | no         | PLIC                       |
| 0x0200_0000 | 64 KB  | no     | no         | CLINT                      |

Anything else faults. See the [Address map](/skinkmax-os/reference/address-map/) for the
devices.

**RAM** is the 0x8000_0000–0x9C7F_FFFF window of the DE10-Nano's DDR3.
The last 64 KB, from 0x9C7F_0000, holds the [log](/skinkmax-os/reference/booting/#the-log);
Linux is given the rest, and keeps 512 KB of it at 0x9C00_0000 for the
Sound Blaster's buffers.

**Video memory** is uncached and works one 64-bit word at a time. Writes
are posted: a store returns as soon as it's queued, and stores land in
order. A read waits for every earlier write. A write to a
[video register](/skinkmax-os/reference/video/) waits until every earlier video memory write
has landed, so a frame drawn and then shown is complete when it's shown.

## Device accesses

Every uncached access reaches its device as one aligned 64-bit word and a
byte mask, so stores of any width reach the device; each register's
description says which bytes it acts on. Registers documented as 64-bit
take a 64-bit access. An access to an offset a device doesn't decode
either faults (a bus error) or is ignored, as each page says.

## DMA and the caches

The SD card and the Sound Blaster read and write RAM by DMA, and the
MiSTer's main program reads and writes
[the shared folder's buffer](/skinkmax-os/reference/mailbox/#the-shared-folder),
none of them looking in the CPU's data cache. Before a device reads a buffer,
write it back with
`cbo.clean` on each 64-byte line. After a device writes one, drop the
lines with `cbo.inval` before reading it. DMA addresses are physical, and
buffers must be 64-byte aligned. The Sound Blaster reaches only the
[last 8 MB of RAM](/skinkmax-os/reference/sound-blaster/#dma).

## Interrupts and the timer

The **CLINT** and **PLIC** are RISC-V's standard ones
(`sifive,clint0` and `sifive,plic-1.0.0` in the device tree).

CLINT, at 0x0200_0000:

| Offset | Register | Notes |
| ------ | -------- | ----- |
| 0x0000 | msip     | bit 0: the machine software interrupt |
| 0x4000 | mtimecmp | 64-bit; the timer interrupt is pending while mtime ≥ mtimecmp; all ones at reset |
| 0xBFF8 | mtime    | 64-bit, counts every CPU clock: 70,000,000 a second; 0 at reset |

Supervisor mode has Sstc's `stimecmp`, compared with the same `mtime`.

PLIC, at 0x0C00_0000: 31 sources, priorities 0–7, two contexts (0 for
machine mode, 1 for supervisor mode), at the standard offsets. All
sources are level-triggered.

| Source | Device |
| ------ | ------ |
| 1 | [video](/skinkmax-os/reference/video/) |
| 2 | [the card](/skinkmax-os/reference/card/) |
| 3 | [the clock](/skinkmax-os/reference/clock/) |
| 4 | [the keyboard](/skinkmax-os/reference/input/#the-keyboard) |
| 5 | [the mouse and pads](/skinkmax-os/reference/input/#the-mouse-and-pads) |
| 7 | [the serial port](/skinkmax-os/reference/serial/) |
| 8 | [the OPL3](/skinkmax-os/reference/opl3/) |
| 9 | [the GUS](/skinkmax-os/reference/gus/) |
| 10 | [the Sound Blaster 16](/skinkmax-os/reference/sound-blaster/) |
