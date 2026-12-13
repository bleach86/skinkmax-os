---
title: "Input"
---

Two devices: the keyboard, as a PS/2 port, and the mouse and pads
together.

## The keyboard

A PS/2 host port, connected to the keyboard the MiSTer presents to the
core. It has the registers of Intel's (Altera's) University Program PS/2
core, so the keyboard is a PC keyboard: scancode set 2, answering the
usual commands (reset, identify, LEDs).

**Base:** 0x1000_4000. **Interrupt:** PLIC source 4, while RE is set and a
byte is waiting. **Linux:** `altera_ps2` for the port and `atkbd` for the
keyboard (`altr,ps2-1.0`).

| Offset | Register | Contents |
| ------ | -------- | -------- |
| 0x0 | DATA    | read: bits 7–0 the oldest byte received, which the read takes; bit 15 the byte is valid; bits 20–16 bytes waiting, this one included. Write: bits 7–0 a byte to send to the keyboard |
| 0x4 | CONTROL | bit 0 RE: interrupt while bytes are waiting. Bit 8 RI: bytes are waiting (read-only). Bit 10 CE: a byte couldn't be sent, no clock or no acknowledgement within 20 ms; any write clears it |

Use 32-bit accesses: a 64-bit read at 0x0 also takes a byte. The receive
FIFO holds 16 bytes; bytes received with errors are dropped. The two
registers repeat every 8 bytes through the page. A reset clears RE and CE
and empties the FIFO.

## The mouse and pads

The mouse and the MiSTer's six pads, as values rather than PS/2 bytes, so
the wheel, the extra mouse buttons and the analogue sticks come through.

**Base:** 0x1000_5000. **Interrupt:** PLIC source 5. **Linux:**
`skinkmax_input` (`skinkmax,input`): one evdev device for the mouse and
one for each pad.

All registers are 64-bit and read-only but IE. Other offsets in the first
0x80 bytes fault; the 0x80 bytes repeat through the page.

| Offset | Register | Contents |
| ------ | -------- | -------- |
| 0x00 | MOUSE  | below. Reading it clears the movement and STATUS bit 0 |
| 0x08 | STATUS | bit 0: the mouse has moved or a button changed since MOUSE was read. Bits 13–8: pad n has changed since PADn was read |
| 0x10 | IE     | bit 0: interrupt on STATUS bit 0. Bit 1: interrupt on any of bits 13–8. 0 at reset |
| 0x40 + 8n | PAD0–PAD5 | below. Reading one clears its STATUS bit |

**MOUSE:**

| Bits  | Contents |
| ----- | -------- |
| 15–0  | movement right since the last read, signed |
| 31–16 | movement up since the last read, signed |
| 47–32 | wheel clicks since the last read, signed |
| 48, 49, 50 | the left, right and middle buttons |
| 63–56 | five more buttons: side, extra, forward, back, task |

The counts stop at the ends of their range rather than wrapping.

**PAD0–PAD5**, the MiSTer's players 1–6:

| Bits  | Contents |
| ----- | -------- |
| 0, 1, 2, 3 | right, left, down, up |
| 4–11  | A, B, X, Y, L, R, Select, Start |
| 39–32 | left stick X, signed, −127 to 127 |
| 47–40 | left stick Y |
| 55–48 | right stick X |
| 63–56 | right stick Y |

The buttons are named as on a SNES pad: A right, B bottom, X top, Y left.
The Linux driver maps them by position: A `BTN_EAST`, B `BTN_SOUTH`, X
`BTN_NORTH`, Y `BTN_WEST`, L and R `BTN_TL` and `BTN_TR`, the d-pad
`ABS_HAT0X` and `ABS_HAT0Y`, the sticks `ABS_X`, `ABS_Y`, `ABS_RX` and
`ABS_RY`.

On a pad without sticks, the MiSTer also sends the d-pad as the left
stick.
