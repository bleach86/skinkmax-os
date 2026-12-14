---
title: "Video"
---

A framebuffer in video memory, shown in one of VGA's two frames, with
VGA's 25.175 MHz pixel clock:

- **640×480 at 60 Hz** (59.94 Hz)
- **640×400 at 70 Hz** (70.09 Hz): the frame VGA's 320×200, 640×400 and
  640×350 modes used

The MiSTer scales either to its HDMI output like any core's picture. The
HDMI output follows a 70 Hz frame only if the MiSTer's `vsync_adjust`
setting is 1 or 2 and the TV takes 70 Hz. Otherwise the scaler shows
it at the HDMI mode's own rate and drops a frame now and then. The analog
VGA output always runs at the frame's own rate.

- **Pixel formats:** 8-bit indexed with a 256-entry palette, 16-bit
  RGB565, 32-bit XRGB8888. RGB565 is widened to 8 bits a colour by
  repeating each field's top bits.
- **Doubling:** 320 pixels across, each shown twice. Each line is shown
  twice too, so 320×240 fills the 480-line frame and 320×200 the 400-line
  one, unless MODE bit 4 is set: then each line is shown once, for 320×400
  and the like.
- **Fewer lines** than the frame are centred, with black above and below:
  640×350 in the 400-line frame shows that way.
- **Page flipping:** MODE, BASE, PITCH and LINES are held until the next
  vblank starts and then change together, so a new frame is never torn.

There's no blitter or 3D: the CPU draws.

**Base:** 0x1000_1000. **Interrupt:** PLIC source 1, while STATUS bit 0
and IRQ bit 0 are both set. **Linux:** `skinkmax_fb`, an fbdev driver
(`skinkmax,video`).

## Registers

| Offset | Register | Reset       | Contents |
| ------ | -------- | ----------- | -------- |
| 0x000  | MODE     | 0           | bits 1–0 format: 0 indexed, 1 RGB565, 2 XRGB8888, 3 black. Bit 2 doubled. Bit 3 on: when 0, no picture is shown. Bit 4 lines once: with bit 2, each line is shown once. Bit 5 70 Hz: the 400-line frame, otherwise the 480-line one |
| 0x008  | BASE     | 0x6000_0000 | the address of the picture's first pixel, in video memory, a multiple of 4 |
| 0x010  | PITCH    | 0           | bits 15–0: bytes from the start of one line to the next, a multiple of 4 |
| 0x018  | LINES    | 0           | bits 8–0: lines in the picture, at most the frame's 480 or 400 (half that when each line is shown twice) |
| 0x020  | STATUS   | 0           | bit 0 vblank: set as each vblank starts, write 1 to clear. Bit 1: in vblank now. Bit 2: a change to MODE, BASE, PITCH or LINES is waiting for the next vblank. Bits 63–32: frames since the core was loaded |
| 0x028  | IRQ      | 0           | bit 0: interrupt on STATUS bit 0 |
| 0x400  | PALETTE  |             | 256 entries of 0x00RRGGBB, entry n at 0x400 + 4n; write only (reads 0) |

Reading MODE, BASE, PITCH or LINES gives the value last written, even
while it waits for the vblank. A change between the two frames happens in
that vblank too: the frame it's in keeps its whole picture and a single
vsync. Palette writes take effect at once. A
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

## Modes under Linux

`skinkmax_fb` takes any mode up to 640×480 and gives the nearest one at
least as big: 320 or 640 pixels across, the lines asked for. It picks the
frame as VGA did. A mode 400 lines high on the screen or less gets the
70 Hz frame, and a taller one gets the 60 Hz frame:

| Mode    | Shown as                          | Frame  |
| ------- | --------------------------------- | ------ |
| 640×480 | as it is                          | 60 Hz  |
| 640×400 | as it is                          | 70 Hz  |
| 640×350 | 25 black lines above and below    | 70 Hz  |
| 320×240 | each pixel and line twice         | 60 Hz  |
| 320×200 | each pixel and line twice         | 70 Hz  |
| 320×400 | each pixel twice, each line once  | 70 Hz  |
| 320×480 | each pixel twice, each line once  | 60 Hz  |

`FBIOGET_VSCREENINFO` reports the frame's timing (`pixclock`, the
margins, `sync`), from which `fbset` works out the refresh rate.
