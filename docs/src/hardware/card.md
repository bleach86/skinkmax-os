# The card

The card has two partitions, built into one image on a PC (see
[The card image](../building/card-image.md)) and written with any imaging
tool:

| Partition | Filesystem | Size    | Holds                                                          |
| --------- | ---------- | ------- | -------------------------------------------------------------- |
| 1         | FAT32      | 256 MiB | `SKINKMAX.BIN`, and room for files to and from other computers |
| 2         | ext4       | 1 GiB   | the root filesystem                                            |

The root filesystem is 1 GiB so the image is small to write; the first
boot grows it to fill the card, as Raspberry Pi OS's does. sfdisk moves
the partition's end in the table, `resizepart` tells the kernel (BLKPG,
which works on a disk in use), and `resize2fs` grows the filesystem while
it's mounted (which needs the kernel's `BLK_DEV_WRITE_MOUNTED`). It skips
the step when less than 16 MiB lies past the partition, as on a card image
the MiSTer mounts. `skinkmax-config`'s Expand Filesystem does the same
later the raspi-config way: the partition now, the filesystem at the next
boot by the `resize2fs_once` service.

**Or an image.** The card can be `card.img` (or any copy of a card)
mounted in the OSD's "Mount SD card image". It's MiSTer's emulated SD card
(`sys/sd_card.sv`) on the same SPI lines, so the boot loader, the engine
and Linux's driver can't tell it from a real one. A mounted image is used
in place of the slot's card; ejecting it (Backspace in its file browser)
gives the slot back. Main remembers the image and mounts it again when the
core loads. Mounting or ejecting one restarts the machine, as Linux looks
for its card only at boot.

MiSTer's emulated card needed fixing to be a card Linux takes: each data
block's CRC16, the CSD and CID sent top byte first (and a CID naming
it `IMAGE`), the SCR, the SD Status
and CMD6's switch status, the voltage window in the OCR, R1's idle bit, and
C_SIZE one less than the image's size (the SD specification's sums).
Main writes a sector to the image as the MiSTer's own card takes it, so
`sd_wcache.sv` (Skink 2's) holds 16 written sectors and sends them behind,
and reads ahead 16 sectors at a time. What it holds is lost if the power
goes or another core loads in the milliseconds before it's sent.

**The controller** at 0x1000_2000 works the card two ways, through one
shifter:

- **Byte by byte,** through SiFive's SPI registers (`sifive,spi0`), with
  8-byte FIFOs. The boot loader starts the card this way.
- **The card engine:** whole SD commands, and blocks in and out of two
  512-byte buffers, or by DMA straight to and from RAM. The boot loader
  reads through it, and Linux's driver uses it with DMA.

The shifter runs on a clock of its own, 140 MHz, twice the CPU's and in
step with it; the 70 MHz side hands it each byte and takes the answer back
across. SCK is 23.3 MHz, 140 MHz divided by 6: a half period is at least
three of the shifter's clocks, so MISO is still sampled 28.6 ns after SCK
falls. The card starts at 400 kHz, as the SD specification asks.

The engine sends a command with its CRC7 and collects R1 and the bytes after
it (R2, R3, R7), waiting out busy if asked. Reading, it waits for each
block's token, takes the data and checks its CRC16. Writing, it sends the
token, the data and its CRC16, finds the card's data response, waits out
busy, and ends a multiple-block write with the stop token. The two buffers
take turns: while the CPU copies one, the engine fills or empties the
other. An interrupt (the PLIC's source 2) says when a buffer is ready or
the operation has finished.

**With DMA** (ECMD bit 14), the engine moves the blocks itself, in 64-byte
lines, to or from a list of up to 32 segments in RAM, each used to its end
in turn: Linux's scatter list for the request. The block length must be a
multiple of 64. Finished waits until the last line is in RAM. An error or
an abort stops after the line it's on, and what's left of the list is the
driver's to clear. The sound and the card share the DDR3 port's DMA a
line at a time, the sound first, as its FIFO is only milliseconds deep.

| Offset      | Register | Contents                                                                                                                        |
| ----------- | -------- | ------------------------------------------------------------------------------------------------------------------------------- |
| 0x00–0x74   |          | SiFive's SPI registers                                                                                                          |
| 0x80        | ECMD     | a 64-bit write starts an operation: abort, command, read or write; the command's index and argument, the block count, flags     |
| 0x88        | EBLKLEN  | bytes in a block, 1–512                                                                                                         |
| 0x90        | ETIMEOUT | bytes to wait for a token, or while busy                                                                                        |
| 0x98        | ESTATUS  | running, buffer ready, finished, which buffer is the CPU's, the error, R1, the byte after it, R3/R7                             |
| 0xA0        | EBUFDONE | the CPU is done with its buffer                                                                                                 |
| 0xA8        | EIE      | interrupt when finished, when a buffer is ready                                                                                 |
| 0xB0        | ECOUNT   | blocks done by the engine, buffers handed over by the CPU (or DMA)                                                              |
| 0xB8        | ESG      | write: add a segment to the DMA list, its physical address and its length in bytes, both multiples of 64; read: segments listed |
| 0xC0        | ESGCLEAR | empty the DMA list (not while running)                                                                                          |
| 0x400–0x7FF |          | the buffers                                                                                                                     |

The driver, `skinkmax_sd.c`, is an MMC host in SPI mode. It gives the
kernel's MMC core the same answers `mmc_spi` does, including trying a
request again after a CRC error, so the MMC core and the block layer run as
they are.

**Why an engine.** With the stock pair, `spi-sifive` and `mmc_spi`, Linux
read the card at a third of what the card can do. Measured on the board:

| Card path               | init's read test | Raw reads, 256 KB | init's write test |
| ----------------------- | ---------------- | ----------------- | ----------------- |
| `mmc_spi`, SCK 11.7 MHz | 113 KB/s         |                   | 141 KB/s          |
| `mmc_spi`, SCK 17.5 MHz | 538 KB/s         | 630 KB/s          | 709 KB/s          |
| the engine, 17.5 MHz    | 1,248 KB/s       | 1,871 KB/s        | 1,029 KB/s        |

init's read test reads an 8 MiB file and works out its CRC-32 as it goes;
its write test writes 4 MiB, `fsync`s and reads it back. Bare metal, the
engine reads 1 MiB at 1,913 KB/s and writes it at 1,890 KB/s. With DMA, a
32 MB file reads back intact at 1.79 MB/s, using 6% of the CPU.

At 11.7 MHz `spi-sifive` waited for an interrupt every 8 bytes; from
12.8 MHz up it polls. At 17.5 MHz, of the 791 µs Linux took for each block:

- **391 µs** went on `spi-sifive`'s loop, against 234 µs on the wire.
- **About 260 µs** went on waiting for the block's token, one-byte SPI
  messages at about 33 µs each. The card itself has the next block ready
  after 6 µs.
- **About 95 µs** went on the CRC16 in software.

The engine does all three in hardware.

**SCK from 17.5 to 23.3 MHz.** Moving the shifter to its own 140 MHz clock
took reading the raw card (`dd` of 64 MiB from `/dev/mmcblk0`) from
1.87 MB/s to 2.28 MB/s.
