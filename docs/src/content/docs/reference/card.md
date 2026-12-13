---
title: "The card"
---

An SD card controller in SPI mode, for the card in the I/O board's slot,
or for the card image mounted in the OSD while one is: software can't
tell them apart. It works the card two ways:

- **Byte by byte,** through a subset of SiFive's SPI controller's
  registers.
- **The card engine,** which sends whole SD commands and moves whole
  blocks, through two 512-byte buffers or by DMA, checking CRCs in
  hardware.

SCK is at most 23.3 MHz. Start the card at 400 kHz or less, as the SD
specification asks.

**Base:** 0x1000_2000, 2 KB. **Interrupt:** PLIC source 2. **Linux:**
`skinkmax_sd`, an MMC host in SPI mode (`skinkmax,sd`).

Registers below 0x80 are 32-bit; the engine's, from 0x80, are 64-bit.
Reads of offsets not listed fault; writes there are ignored.

## The SPI registers

| Offset | Register | Reset | Contents |
| ------ | -------- | ----- | -------- |
| 0x00 | sckdiv  | 3 | bits 11–0: div. SCK = 140 MHz / (2 × max(div + 1, 3)) |
| 0x04 | sckmode | 0 | bit 0 phase, bit 1 polarity |
| 0x10 | csid    | 0 | reads 0; only chip select 0 exists |
| 0x14 | csdef   | 1 | bit 0: chip select's inactive level |
| 0x18 | csmode  | 0 | bits 1–0: 0 auto, 2 hold, 3 off |
| 0x40 | fmt     | 0x0008_0000 | bit 2 LSB first, bit 3 direction (1: received bytes aren't kept). Frames are always 8 bits, one data line |
| 0x48 | txdata  |   | write bits 7–0 to send a byte (dropped if full); read: bit 31 full |
| 0x4C | rxdata  |   | read: bit 31 empty, else bits 7–0 the oldest byte received, which the read takes |
| 0x50 | txmark  | 0 | bits 2–0 |
| 0x54 | rxmark  | 0 | bits 2–0 |
| 0x70 | ie      | 0 | bit 0 txwm, bit 1 rxwm |
| 0x74 | ip      |   | bit 0 txwm: fewer than txmark bytes to send; bit 1 rxwm: more than rxmark bytes received |

The FIFOs hold 8 bytes each way. A byte received while the receive FIFO
is full is lost. delay0 and delay1 (0x28, 0x2C) can be written and read
but have no effect; fctrl and ffmt (0x60, 0x64) read 0.

Read rxdata with a 32-bit load: a 64-bit load at 0x48 also takes a byte.

## The card engine

Write ECMD to start an operation. The engine sends the command (with its
CRC7), reads R1 and any bytes after it, then for a read or write moves the
blocks:

- **Reading,** it waits for each block's start token, takes the block and
  its CRC16, and checks the CRC if asked.
- **Writing,** it sends the start token, the block and its CRC16, checks
  the card's data response and waits while the card is busy; a
  multiple-block write ends with the stop token.

Without DMA, blocks go through two 512-byte buffers that take turns:
while the CPU fills or empties one, the engine works on the other. When
the CPU's buffer is ready (ESTATUS bit 1), the CPU reads or fills it and
writes EBUFDONE to hand it back.

With DMA (ECMD bit 14), the engine moves the blocks itself to or from a
list of segments in RAM, used in order, each to its end. Build the list
with ESG before starting. The block length must be a multiple of 64. See
[DMA and the caches](/skinkmax-os/reference/machine/#dma-and-the-caches).

| Offset | Register | Reset | Contents |
| ------ | -------- | ----- | -------- |
| 0x80 | ECMD     | 0   | starts an operation: below |
| 0x88 | EBLKLEN  | 512 | bits 9–0: bytes in a block, 1–512 |
| 0x90 | ETIMEOUT | 0   | bits 31–0: bytes to wait for a block's token, or while the card is busy |
| 0x98 | ESTATUS  |     | below |
| 0xA0 | EBUFDONE |     | write anything: the CPU is done with its buffer |
| 0xA8 | EIE      | 0   | bit 0: interrupt when finished. Bit 1: interrupt when the CPU's buffer is ready |
| 0xB0 | ECOUNT   | 0   | bits 15–0: blocks the engine has done. Bits 31–16: buffers handed back (by EBUFDONE or DMA) |
| 0xB8 | ESG      |     | write (64-bit): add a segment to the DMA list. Bits 31–6 its physical address, bits 63–38 its length in 64-byte lines. Read: bits 5–0, segments in the list. The list holds 32 |
| 0xC0 | ESGCLEAR |     | write anything: empty the DMA list. Ignored while running |
| 0x400 |         |     | buffer 0, 512 bytes |
| 0x600 |         |     | buffer 1, 512 bytes |

**ECMD**, written as one 64-bit store:

| Bits  | Contents |
| ----- | -------- |
| 2–0   | the operation: 0 abort, 1 command only, 2 read, 3 write |
| 3     | R1b: wait while the card is busy after R1 |
| 5–4   | bytes after R1: 0 none, 1 one (R2), 2 four (R3, R7) |
| 6     | multiple-block write: 0xFC tokens and the 0xFD stop token |
| 7     | check each block's CRC16 |
| 13–8  | the command's index |
| 14    | DMA |
| 31–16 | blocks to read or write |
| 63–32 | the command's argument |

Don't write ECMD while an operation is running, except to abort: the
running operation uses the new value.

**ESTATUS:**

| Bits  | Contents |
| ----- | -------- |
| 0     | running |
| 1     | the CPU's buffer is ready |
| 2     | finished (with DMA, once the last line is in RAM) |
| 3     | which buffer is the CPU's: 0 or 1 |
| 6–4   | the error, below |
| 15–8  | R1 |
| 23–16 | the byte after R1 (R2); or the error token (error 3) or the data response (error 5) |
| 63–32 | the four bytes after R1 (R3, R7), the first in bits 63–56 |

| Error | Meaning |
| ----- | ------- |
| 0 | none |
| 1 | no R1 within 16 bytes |
| 2 | no block token within ETIMEOUT bytes |
| 3 | the card sent an error token |
| 4 | a block's CRC16 was wrong |
| 5 | the card refused a written block |
| 6 | the card was still busy after ETIMEOUT bytes |
| 7 | aborted |

An error or an abort stops the operation. With DMA, it stops after the
line in progress; clear the list with ESGCLEAR before the next.

The interrupt is the SPI registers' (ie and ip) or the engine's (EIE and
ESTATUS bits 2 and 1).
