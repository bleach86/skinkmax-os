---
title: "What you need"
---

**Hardware:**

- **A MiSTer** (a DE10-Nano) with the **128 MB SDRAM board**. Skink Max
  keeps its screen in the SDRAM, so it won't run without one.
- **An SD card of 2 GB or more** for Skink Max, in the **I/O board's SD
  slot**. This is the slot on the I/O board, not the DE10-Nano's own slot
  where the MiSTer's card lives. Without an I/O board slot, Skink Max can
  run from a card image file on the MiSTer's own card instead: see
  [Setting it up](/skinkmax-os/getting-started/setting-up/#no-sd-slot-use-a-card-image).
- **A keyboard.** A mouse and pads are optional.
- **A network connection on the MiSTer**, wired or Wi-Fi, if Skink Max
  should be on the network. It uses the MiSTer's. For the faster
  [Ethernet](/skinkmax-os/getting-started/network/#ethernet), the MiSTer
  needs to be wired.

**Files,** all free to download:

| File                  | Where from                                                                                                  | What it is               |
| --------------------- | ----------------------------------------------------------------------------------------------------------- | ------------------------ |
| `SkinkMax_DATE.rbf`   | the newest in [SkinkMax_MiSTer's releases folder](https://github.com/MiSTer-devel/SkinkMax_MiSTer/tree/skinkmax/releases) | the core                 |
| `boot1.rom`           | the newest [card release](https://github.com/bleach86/skinkmax-os/releases/latest)                         | the boot loader          |
| `skinkmax-DATE.zip`   | the same card release                                                                                       | the card image           |

**On your PC:** a way to write an image to an SD card, such as
[balenaEtcher](https://etcher.balena.io) or
[Raspberry Pi Imager](https://www.raspberrypi.com/software/), and a way to
copy files to the MiSTer (its SD card in your PC, or over the network as
you usually do).

Next: [Setting it up](/skinkmax-os/getting-started/setting-up/).
