---
title: "The serial port"
---

A 16550-type UART with the registers of Synopsys DesignWare's APB UART,
connected to the MiSTer's own UART. The network runs over it: the MiSTer's
UART PPP mode is the other end (see
[The network and SSH](/skinkmax-os/getting-started/network/)). It isn't a console.

It has FIFOs of 1,024 bytes each way, and hardware flow control (RTS and
CTS) that works. The divisor counts a 100 MHz clock, as on the MiSTer's
side: baud = 100 MHz / (16 × divisor). The MiSTer's PPP mode runs at
3,000,000 baud, which divisor 2 gives as 3.125 Mbaud.

**Base:** 0x1000_8000. **Interrupt:** PLIC source 7. **Linux:**
`8250_dw` (`snps,dw-apb-uart`; `reg-shift` 2, `reg-io-width` 4,
`clock-frequency` 100 MHz).

| Offset | Register | Notes |
| ------ | -------- | ----- |
| 0x00 | RBR / THR / DLL | a read takes a byte (0 when empty); a write to a full FIFO is dropped |
| 0x04 | IER / DLH | IER bits 3–0 |
| 0x08 | IIR / FCR | FCR bits 7–6 set the receive trigger: 1, 256, 512 or 1,022 bytes |
| 0x0C | LCR | always writable |
| 0x10 | MCR | bit 5 AFE: automatic flow control |
| 0x14 | LSR | |
| 0x18 | MSR | DCD always reads 1 |
| 0x1C | SCR | |
| 0x7C | USR | bit 0 busy, bit 1 transmit FIFO not full, bit 2 transmit FIFO empty, bit 3 receive FIFO not empty, bit 4 receive FIFO full |
| 0x80 | TFL | bytes in the transmit FIFO |
| 0x84 | RFL | bytes in the receive FIFO |
| 0xF4 | CPR | 0x0040_0412 |

The registers are 32-bit, as DesignWare's, and their bits are the
16550's. Offsets not listed read 0 and ignore writes. The registers
repeat every 0x100 through the page.
