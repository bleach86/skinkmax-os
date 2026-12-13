---
title: "Booting"
---

## How a program starts

The core has no ROM. When it loads, the MiSTer sends `games/SkinkMax/boot1.rom`
into RAM at 0x8000_0000, and the CPU starts there in machine mode. The
OSD's **Load program** sends a `.BIN` file the same way, in its place.
Until a program has arrived, the CPU is held in reset.

The core keeps a copy of a program of up to 16 KB and writes it back to
0x8000_0000 on every reset, so a reset (the OSD's, or the reset register
below) starts the same program again from scratch. A bigger program loads
and runs, but a reset restarts whatever is left of it in RAM.

A bare-metal program is a flat binary linked at 0x8000_0000. skinkmax-os's
`lib/` has a start file, a linker script, a small C library and the
register definitions; its test programs are examples (see
[The boot loader](/skinkmax-os/building/boot-loader/)).

## What the boot loader does

`boot1.rom`, the boot loader:

1. Moves itself up to 0x8F80_0000.
2. Starts the card in the I/O board's slot (or the mounted card image)
   and finds the first partition, which must be FAT32.
3. Shows `SKINKMAX.PIC` on the screen if the partition has one, and
   reads `SKINKMAX.BIN` from the partition's root folder to 0x8000_0000,
   showing its progress.
4. Jumps to 0x8000_0000 in machine mode.

`SKINKMAX.BIN` can be at most 240 MB (up to the loader at 0x8F80_0000).
If any step fails, the boot loader says why on the screen and stops.

## SKINKMAX.BIN

Skink Max's `SKINKMAX.BIN` is:

| Offset   | What |
| -------- | ---- |
| 0        | OpenSBI, with its platform for Skink Max and the device tree built in |
| 0x20_0000 | the Linux kernel's `Image` |

OpenSBI starts the kernel in supervisor mode at 0x8020_0000. Until the
framebuffer driver is up, the kernel's early messages go through
OpenSBI's console (`earlycon=sbi`), which draws them on the screen.

On Skink Max, `SKINKMAX.BIN` is rebuilt by base-skinkmax's kernel hook
whenever the kernel or OpenSBI package is installed or upgraded, so the
next boot runs the newest.

## The system registers

At 0x1000_0000:

| Offset | Register | Access | Contents |
| ------ | -------- | ------ | -------- |
| 0x00   | LOG      | write  | bits 7–0: a byte to append to the log; reads 0 |
| 0x08   | TIMEBASE | read   | mtime's rate in Hz: 70,000,000. A write faults |
| 0x10   | RESET    | write  | writing 0x7777 in bits 15–0 (a 16-bit or wider store) restarts the machine: the CPU is held, the program's copy is written back to 0x8000_0000 and the CPU starts there. Other values are ignored; reads 0 |

0x18–0xFFF faults.

## The log

A byte written to LOG is appended to a log in RAM, which can be read from
the MiSTer's own Linux while the program runs: `tools/readlog.sh
root@mister` in the core's repository prints it. The log is the last 64 KB of RAM: a 64-bit
count of bytes at 0x9C7F_0000, then the bytes from 0x9C7F_0008, up to
0xFFF8 of them; more are dropped. The MiSTer sees it at physical address
0x3FFF_0000. A store to LOG waits until the previous
byte is in RAM.

The boot loader logs what it does here. Linux doesn't use the log, and is
given the RAM below it.
