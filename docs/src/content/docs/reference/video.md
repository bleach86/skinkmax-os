---
title: "Video"
---

A framebuffer in video memory, shown at 640×480, 60 Hz. The MiSTer scales
it to its HDMI output like any core's picture.

- **Pixel formats:** 8-bit indexed with a 256-entry palette, 16-bit
  RGB565, 32-bit XRGB8888. RGB565 is widened to 8 bits a colour by
  repeating each field's top bits.
- **Doubling:** 320 pixels across, each line shown twice: 320×240 fills
  the screen.
- **Fewer lines** than the screen are centred, with black above and below:
  320×200 shows that way.
- **Page flipping:** MODE, BASE, PITCH and LINES are held until the next
  vblank starts and then change together, so a new frame is never torn.

There's no blitter or 3D: the CPU draws.

**Base:** 0x1000_1000. **Interrupt:** PLIC source 1, while STATUS bit 0
and IRQ bit 0 are both set. **Linux:** `skinkmax_fb`, an fbdev driver
(`skinkmax,video`).

## Registers

| Offset | Register | Reset       | Contents |
| ------ | -------- | ----------- | -------- |
| 0x000  | MODE     | 0           | bits 1–0 format: 0 indexed, 1 RGB565, 2 XRGB8888, 3 black. Bit 2 doubled. Bit 3 on: when 0, no picture is shown |
| 0x008  | BASE     | 0x6000_0000 | the address of the picture's first pixel, in video memory, a multiple of 4 |
| 0x010  | PITCH    | 0           | bits 15–0: bytes from the start of one line to the next, a multiple of 4 |
| 0x018  | LINES    | 0           | bits 8–0: lines in the picture, at most 480 (240 doubled) |
| 0x020  | STATUS   | 0           | bit 0 vblank: set as each vblank starts, write 1 to clear. Bit 1: in vblank now. Bit 2: a change to MODE, BASE, PITCH or LINES is waiting for the next vblank. Bits 63–32: frames since the core was loaded |
| 0x028  | IRQ      | 0           | bit 0: interrupt on STATUS bit 0 |
| 0x400  | PALETTE  |             | 256 entries of 0x00RRGGBB, entry n at 0x400 + 4n; write only (reads 0) |

Reading MODE, BASE, PITCH or LINES gives the value last written, even
while it waits for the vblank. Palette writes take effect at once. A
palette entry is written whole: write it with a 32-bit or 64-bit store.

Other offsets fault.

## Showing a frame

1. Draw the frame in video memory.
2. Write BASE (and MODE, PITCH and LINES if they change).
3. Wait for STATUS bit 0 (clear it first), or the interrupt. The new frame
   is on screen from that vblank.

Under Linux, `FBIOPAN_DISPLAY` with `FB_ACTIVATE_VBL` does the same and
returns once the flip has happened, and `FBIO_WAITFORVSYNC` waits for the
next vblank.
