---
title: "The boot loader"
---

`boot/` in skinkmax-os builds `boot1.rom`, the program the core starts.
It reads `SKINKMAX.BIN` from the card's FAT partition and starts it (see
[Booting](/skinkmax-os/reference/booting/)).

## What it needs

LLVM 15 or later: `clang`, `ld.lld` and `llvm-objcopy`. The Makefiles
use the `-19` names by default (Debian's and Ubuntu's `clang-19`,
`lld-19` and `llvm-19` packages); for others set `LLVM_SUFFIX`, for
example `LLVM_SUFFIX=` for unversioned names.

## Building it

```
make -C boot
```

gives `boot/build/boot1.rom`. It must stay within 16 KB, the most the
core keeps of it. Copy it to `games/SkinkMax` on the MiSTer and load the
core.

The boot loader is published with each card release, built by the
**Card image** workflow. The **Boot loader** workflow
(`.github/workflows/boot.yml`) builds it on every push that changes
`boot/` or `lib/`, to check it still builds and fits.

## The hardware tests

The other folders ending in `test` are bare-metal programs that check one
part of the hardware each. They build the same way and run in place of
the boot loader: copy a test's `build/boot1.rom` to `games/SkinkMax` and
load the core. Results show on the screen.

| Test        | Checks                                                     |
| ----------- | ---------------------------------------------------------- |
| `fbtest`    | the framebuffer                                            |
| `plictest`  | the interrupt controller, with vblank as the source        |
| `sdtest`    | the card engine, against the card in the slot              |
| `devtest`   | the clock, keyboard, mouse, pads and sound                 |
| `dmatest`   | DMA, and the cache instructions around it                  |
| `rngtest`   | the random number generator                                |
| `resettest` | restarting the machine                                     |
| `uarttest`  | the serial link to the MiSTer, with `tools/uartbench.py`   |
| `nettest`   | the mailbox the network bridge trades frames through       |

`make SIM=1` in a test's folder builds it for
[the simulator](/skinkmax-os/building/core/#the-simulator) instead, into `build-sim/`.

Put `boot1.rom` back when you're done.
