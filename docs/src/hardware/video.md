# Video

- **One timing: 640×480 at 60 Hz.** This is the same VGA timing as Skink 2,
  and MiSTer's scaler takes it to HDMI.
- **Three pixel formats:**
  - 8-bit indexed, with a 256-entry palette in block RAM
  - 16-bit RGB565
  - 32-bit XRGB8888

  The format is only a scanout setting, so offering all three costs little
  hardware. 8-bit indexed is what old games draw in, so a port needs no colour
  conversion on the CPU.

- **Pixel doubling:** 320×240 shown at 640×480. 320×200 shows the same way,
  with black bands above and below.
- **Page flipping:** a base-address register that takes effect at vblank,
  plus a vblank interrupt through the PLIC. This gives double buffering with
  no tearing.
- **No blitter.** One gets added if a real program shows the CPU
  is the bottleneck when drawing.

Scanout bandwidth from the SDRAM, at 60 Hz:

| Mode                 | Per frame      | Per second     |
| -------------------- | -------------- | -------------- |
| 640×480, 8-bit       | 300 KB         | 18.4 MB/s      |
| 640×480, 16-bit      | 600 KB         | 36.9 MB/s      |
| 640×480, 32-bit      | 1.2 MB         | 73.7 MB/s      |
| 320×240 doubled, any | ¼ of the above | ¼ of the above |

At 116.67 MHz and 16 bits the SDRAM peaks at 233 MB/s, so even the 32-bit
mode leaves most of it to the CPU. The SDRAM is uncached.

**Measured in bring-up step 2**, on the hardware with scanout running:

| Measure                         | Result                  |
| ------------------------------- | ----------------------- |
| Memory test, all 128 MB         | 0 errors                |
| Write, 128 MB straight          | 31.4 MB/s               |
| Read, 128 MB straight           | 16.2 MB/s               |
| Frame copied from DDR3 to SDRAM | 35–48 MB/s, by mode     |
| 640×480 XRGB8888 frame copy     | 24.3 ms                 |
| Frame rate                      | 59.52 Hz                |
| Page flips                      | 300 flips in 300 frames |

The copies are 64-bit stores. Each store is its own SDRAM access, so the
rate is set by the time a store takes to cross into the SDRAM's clock and
open and close a row, not by the SDRAM's peak. A full 32-bit frame still
copies in under two frames.

## Video registers

At 0x1000_1000. MODE, BASE, PITCH and LINES are held until the next vblank
starts, so they all change together between frames.

| Offset | Register | Contents                                                                                  |
| ------ | -------- | ----------------------------------------------------------------------------------------- |
| 0x000  | MODE     | bits 1–0 format (0 8-bit indexed, 1 RGB565, 2 XRGB8888), bit 2 doubled, bit 3 on          |
| 0x008  | BASE     | the first line's address in the SDRAM, a multiple of 4                                    |
| 0x010  | PITCH    | bytes from one line to the next, a multiple of 4                                          |
| 0x018  | LINES    | lines in the picture, up to 480 (240 doubled); fewer are centred with black bands         |
| 0x020  | STATUS   | bit 0 vblank (write 1 to clear), bit 1 in vblank, bit 2 change pending; bits 63–32 frames |
| 0x028  | IRQ      | bit 0: interrupt on STATUS bit 0                                                           |
| 0x400  | PALETTE  | 256 entries of 0x00RRGGBB, entry n at 0x400 + 4n, written with 32- or 64-bit stores       |

RGB565 is widened to 8 bits a colour by repeating each field's top bits.

Linux's driver, `skinkmax_fb`, is an fbdev driver. A program flips between
pages by panning (`FBIOPAN_DISPLAY`; with `FB_ACTIVATE_VBL` it returns once
the flip has happened), and `FBIO_WAITFORVSYNC` waits for the next vblank,
which the vblank interrupt counts. MODE, BASE, PITCH and LINES take effect
together at the next vblank. Doom and Duke Nukem 3D draw this way.

These features would also map straight onto a KMS/DRM driver: the three
formats are DRM's C8, RGB565 and XRGB8888, and the base register handles
DRM's page flip. There isn't one yet.

## The console

From the first kernel message, the console is on the screen:

1. **Before Linux has a framebuffer driver,** it prints through
   `earlycon=sbi`, which hands each character to OpenSBI. Our OpenSBI platform
   code draws the characters into the framebuffer.
2. **Once `skinkmax_fb` is up,** fbcon takes over.

The serial port isn't a console; it carries the network (see
[Networking](networking.md)).
