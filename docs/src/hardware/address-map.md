# Address map

| Address     | What                                 |
| ----------- | ------------------------------------ |
| 0x0000_0000 | boot ROM (block RAM)                 |
| 0x0200_0000 | CLINT: timer and software interrupts |
| 0x0C00_0000 | PLIC: device interrupts              |
| 0x1000_0000 | our devices, below                   |
| 0x6000_0000 | SDRAM, video memory                  |
| 0x8000_0000 | main RAM, the DDR3 window            |

Our devices each have a 4K page, and most an interrupt through the PLIC:

| Address     | Device                                                                 | PLIC source |
| ----------- | ---------------------------------------------------------------------- | ----------- |
| 0x1000_1000 | video, see [Video](video.md)                                        | 1           |
| 0x1000_2000 | the card, see [The card](card.md)                               | 2           |
| 0x1000_3000 | the clock, see [The clock](clock.md)                            | 3           |
| 0x1000_4000 | the keyboard, see [Input](input.md)                                 | 4           |
| 0x1000_5000 | the mouse and pads, see [Input](input.md)                           | 5           |
| 0x1000_6000 | sound, see [Sound](sound.md)                                        | 6           |
| 0x1000_7000 | random numbers, see [Random numbers](random.md)             | none        |
| 0x1000_8000 | the serial port, see [Networking](networking.md)                    | 7           |
| 0x1000_9000 | the DDR3 port's counters, see [Memory counters](memory-counters.md) | none        |
| 0x1000_A000 | the OPL3, see [Sound](sound.md)                                     | 8           |

The CLINT and PLIC are RISC-V's standard pair, so the kernel's own drivers run
them. The timer, `mtime`, counts every clock of the CPU's 70 MHz, which the
device tree gives as the timebase.
