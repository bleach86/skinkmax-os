# Booting

1. The MiSTer loads the core, then `boot1.rom`, our boot loader (8 KB), at
   the bottom of RAM, and the CPU starts there. It has to fit the core's
   16 KB copy of `boot1.rom`, which a reboot replays.
2. The boot loader moves itself to the top of the first 256 MB, out of the
   way, and starts the card. It reads `SKINKMAX.BIN` from the root of the
   card's first partition (FAT32) into the bottom of RAM and jumps to it.
   It reads through the card engine, as Linux's driver does: each run of
   consecutive clusters is one multiple-block read (CMD18, stopped by
   CMD12), with each block's CRC checked in hardware. A file copied onto a
   fresh card is one run. What it does shows on the screen, with a progress
   bar, under `SKINKMAX.PIC` if the partition has one (a picture, 640 × 360
   at most, made by base-skinkmax's `mkpic.py`).
3. `SKINKMAX.BIN` is OpenSBI with the device tree built in, then the kernel
   2 MB up. OpenSBI starts the kernel in supervisor mode.
4. The kernel mounts the card's second partition (ext4) as its root and
   starts `/sbin/init`, which is dinit.

The core has no boot ROM of its own yet; MiSTer's loader stands in for it.

`SKINKMAX.BIN` is made on Skink Max itself: when the kernel or OpenSBI
package is installed or upgraded, base-skinkmax's kernel hook
(`/usr/lib/kernel.d/99-skinkmax-kernel.sh`) puts the newest kernel 2 MB
after OpenSBI and writes the result to `/boot`, the FAT partition. So
`apk upgrade` updates the system, and the next boot runs it.

**OpenSBI** runs our own platform, not its generic one. It sets up the CLINT,
the PLIC and the screen, and its console draws on the framebuffer. It reports
the Smaia extension because VexiiRiscv has Smaia's `mtopi` register, which
OpenSBI then uses to find the pending interrupt; VexiiRiscv has none of
Smaia's other registers, which only matter with AIA interrupt controllers.
