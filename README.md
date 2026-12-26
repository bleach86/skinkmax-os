# Skink Max

Skink Max is a computer that runs on the [MiSTer FPGA](https://github.com/MiSTer-devel/Wiki_MiSTer/wiki):
a 64-bit RISC-V CPU with its own video, sound, card slot and input, running
the stock Linux kernel and [Chimera Linux](https://chimera-linux.org)'s
userland. `apk upgrade` keeps it up to date, the kernel included.

This repository holds its software outside the packages: the boot loader,
the card image, the hardware tests and the documentation.

- **Docs:** <https://bleach86.github.io/skinkmax-os/>
- **The core:** [SkinkMax_MiSTer](https://github.com/MiSTer-devel/SkinkMax_MiSTer), its builds in [releases](https://github.com/MiSTer-devel/SkinkMax_MiSTer/tree/skinkmax/releases)
- **Card images:** [releases](https://github.com/bleach86/skinkmax-os/releases/latest)
- **Packages:** built by [skinkmax-cports](https://github.com/bleach86/skinkmax-cports)
  (branch `skinkmax`), published in [skinkmax-packages](https://github.com/bleach86/skinkmax-packages)

## Getting started

Download the newest card image, write it to an SD card with balenaEtcher
or Raspberry Pi Imager, put it in the MiSTer I/O board's slot and load the
core. The first boot grows the filesystem to fill the card and sets up
your user. See [Getting started](https://bleach86.github.io/skinkmax-os/getting-started/what-you-need/).

## What's here

| Folder     | What it is                                                                 |
| ---------- | -------------------------------------------------------------------------- |
| `boot/`    | the boot loader, `boot1.rom`: loads `SKINKMAX.BIN` from the card           |
| `card/`    | the card image, built from the packages without root (`make`)              |
| `docs/`    | the documentation, a [Starlight](https://starlight.astro.build) site       |
| `tools/`   | `mkcard.sh`, which makes the image, and helpers for the tests              |
| `lib/`     | the toolchain settings and small C library the bare-metal programs share   |
| `*test/`   | bare-metal tests of the hardware, run in place of the boot loader          |

The tests:

| Test         | What it checks                                               |
| ------------ | ------------------------------------------------------------ |
| `fbtest/`    | the framebuffer                                              |
| `plictest/`  | the interrupt controller (PLIC), with vblank as the source   |
| `sdtest/`    | the card engine, against a real card in SPI mode             |
| `devtest/`   | the clock, keyboard, mouse, pads and sound                   |
| `dmatest/`   | DMA, and the cache-block instructions that keep out of its way |
| `rngtest/`   | the random number generator                                  |
| `resettest/` | starting again: the loaded program's copy and the reset register |
| `uarttest/`  | the serial link to the MiSTer, measured by `tools/uartbench.py` |
| `nettest/`   | the mailbox the network bridge trades frames through         |

The bare-metal programs build with LLVM (clang and ld.lld, 15 or later):
`make` in the folder gives `build/boot1.rom`, which goes in the core's
games folder, `games/SkinkMax`. See
[Building it](https://bleach86.github.io/skinkmax-os/building/core/)
for the core, the packages and the card.

## CI

- **Docs** (`.github/workflows/docs.yml`): builds the docs and publishes
  them on GitHub Pages, on each push that changes `docs/`.
- **Card image** (`.github/workflows/card.yml`): builds the card from the
  published packages. Run by hand, it publishes a release.
- **Boot loader** (`.github/workflows/boot.yml`): builds `boot1.rom` on
  each push that changes `boot/` or `lib/`, to check it still builds and
  fits.

## Licence

GPL-3.0-or-later: see [LICENSE](LICENSE). `lib/font8x8_basic.h` is
Daniel Hepper's public domain 8×8 font.
