# The FAT partition

The card's first partition is FAT32, so any computer can read and write
it. On Skink Max it's mounted at `/boot`.

It holds:

| File            | What it is                                                     |
| --------------- | -------------------------------------------------------------- |
| `SKINKMAX.BIN`  | the system: the firmware and the kernel, which the boot loader reads |
| `SKINKMAX.PIC`  | the picture the boot loader shows                              |
| `vmlinux-*`, `config-*` | the kernel the system was made from, and its build settings |

`SKINKMAX.BIN` is remade whenever the kernel or firmware package is
upgraded, so it's always the newest kernel. Leave these files alone.

Before the first boot, it can also hold `userconf.txt` and
`authorized_keys`, which set up your user without a screen: see
[Without a screen](../getting-started/first-boot.md#without-a-screen). The
first boot deletes them.

The rest of its 256 MiB is free, for moving files between Skink Max and
another computer: put the card in the other computer, copy files on or off
the FAT partition, and they're in `/boot` on Skink Max. Writing there
needs root.
