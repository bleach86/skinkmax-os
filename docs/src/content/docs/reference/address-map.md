---
title: "Address map"
---

Every address the CPU can reach, and the device at each one. An access to
any address not listed here faults.

## Regions

| Address     | Size   | What                                     |
| ----------- | ------ | ---------------------------------------- |
| 0x0200_0000 | 64 KB  | the CLINT: see [The machine](/skinkmax-os/reference/machine/#the-clint) |
| 0x0C00_0000 | 64 MB  | the PLIC: see [The machine](/skinkmax-os/reference/machine/#the-plic) |
| 0x1000_0000 | 4 KB each | the devices, below                    |
| 0x1FF0_0000 | 64 KB  | [the mailbox](/skinkmax-os/reference/mailbox/), shared with the MiSTer. Cores from 20261222 |
| 0x6000_0000 | 127 MB | video memory                             |
| 0x67F0_0000 | 1 MB   | [the GUS's memory](/skinkmax-os/reference/gus/) |
| 0x8000_0000 | 456 MB | RAM                                      |

There's nothing at 0x0000_0000. The CPU starts in RAM: see
[Booting](/skinkmax-os/reference/booting/).

## Devices

| Address     | Device                                   | PLIC source | Device tree           | Linux driver      |
| ----------- | ---------------------------------------- | ----------- | --------------------- | ----------------- |
| 0x1000_0000 | [the log, timebase and reset](/skinkmax-os/reference/booting/#the-system-registers) | none | none            | none              |
| 0x1000_1000 | [video](/skinkmax-os/reference/video/)                        | 1           | `skinkmax,video`      | `skinkmax_fb`     |
| 0x1000_2000 | [the card](/skinkmax-os/reference/card/)                      | 2           | `skinkmax,sd`         | `skinkmax_sd`     |
| 0x1000_3000 | [the clock](/skinkmax-os/reference/clock/)                    | 3           | `google,goldfish-rtc` | `rtc-goldfish`    |
| 0x1000_4000 | [the keyboard](/skinkmax-os/reference/input/#the-keyboard)    | 4           | `altr,ps2-1.0`        | `altera_ps2`, `atkbd` |
| 0x1000_5000 | [the mouse and pads](/skinkmax-os/reference/input/#the-mouse-and-pads) | 5  | `skinkmax,input`      | `skinkmax_input`  |
| 0x1000_6000 | [the core's version](/skinkmax-os/reference/machine/#the-cores-version) | none | `skinkmax,sound` | none             |
| 0x1000_6100 | [the watchdog](/skinkmax-os/reference/machine/#the-watchdog). Cores from 20261227 | none | `xlnx,xps-timebase-wdt-1.00.a` | `of_xilinx_wdt` |
| 0x1000_7000 | [random numbers](/skinkmax-os/reference/random/)              | none        | `skinkmax,rng`        | `skinkmax_rng`    |
| 0x1000_8000 | [the serial port](/skinkmax-os/reference/serial/)             | 7           | `snps,dw-apb-uart`    | `8250_dw`         |
| 0x1000_9000 | [memory counters](/skinkmax-os/reference/counters/)           | none        | none                  | none              |
| 0x1000_A000 | [the OPL3](/skinkmax-os/reference/opl3/)                      | 8           | `skinkmax,opl3`       | `skinkmax_sb`     |
| 0x1000_B000 | [the GUS](/skinkmax-os/reference/gus/)                        | 9           | `skinkmax,gus`        | `skinkmax_gus`    |
| 0x1000_C000 | [the Sound Blaster 16](/skinkmax-os/reference/sound-blaster/) | 10          | `skinkmax,sb16`       | `skinkmax_sb`     |

The rest of 0x1000_0000–0x1FFF_FFFF faults. So does the mailbox on cores
before 20261222.
