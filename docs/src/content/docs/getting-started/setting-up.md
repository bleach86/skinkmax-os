---
title: "Setting it up"
---

## 1. Write the card

Write `skinkmax-DATE.zip` to the SD card for Skink Max. This erases
everything on the card.

- **balenaEtcher:** Flash from file, pick the `.zip`, pick the card, Flash.
- **Raspberry Pi Imager:** Operating System → Use custom, pick the `.zip`,
  pick the card, then Write. Say no if it offers to apply OS customisation
  settings: they're for Raspberry Pi OS.
- **Linux, from a terminal:**

  ```
  unzip -p skinkmax-DATE.zip | sudo dd of=/dev/sdX bs=4M conv=fsync status=progress
  ```

  `/dev/sdX` is the whole card (`lsblk` shows which), not a partition on
  it like `/dev/sdX1`.

If you want to set it up without a screen and keyboard, add the two files
described in [First boot](/skinkmax-os/getting-started/first-boot/#setting-up-without-a-screen) to
the card now, before it goes in the MiSTer.

## 2. Copy the core and the boot loader to the MiSTer

On the MiSTer's own SD card:

| File                | Goes in              |
| ------------------- | -------------------- |
| `SkinkMax_DATE.rbf` | `_Computer`          |
| `boot1.rom`         | `games/SkinkMax`     |

Make the `games/SkinkMax` folder if it isn't there. The core loads
`boot1.rom` from it every time it starts.

## 3. Put the card in and load the core

Put Skink Max's card in the I/O board's SD slot, then load **SkinkMax**
from the MiSTer's Computer menu. Go on to [First boot](/skinkmax-os/getting-started/first-boot/).

## A smoother picture

Over HDMI, text and pictures can look jagged. The MiSTer stretches Skink
Max's 640×480 picture to fit your screen, and without a video filter it
only repeats pixels. To set one:

1. In the Skink Max core, open the OSD (F12), press the right arrow for
   the system page and choose **Video processing**.
2. Change **Video filter** from **NearNeighbour** to **From file**.
3. On the line below it, open the **Upscaling - Recommended** folder and
   pick **GS_Sharpness_050.txt**.

A higher number is sharper, a lower one softer. The MiSTer remembers the
filter for the core, and other cores keep theirs.

If the list is empty, the filters aren't on your MiSTer yet: its update
script downloads them.

## No SD slot? Use a card image

Skink Max can use a card image file on the MiSTer's own SD card in place
of a card in the slot:

1. Unzip `skinkmax-DATE.zip` on your PC. It holds one file,
   `skinkmax-DATE.img`.
2. Copy the `.img` into `games/SkinkMax` on the MiSTer's SD card.
3. Load the core, open the OSD (F12), choose **Mount SD card image** and
   pick the `.img`.

Skink Max restarts and boots from the image. The MiSTer remembers it and
mounts it again each time the core loads. To go back to the slot's card,
open the same menu item and press Backspace in the file browser.

An image works like a card, with two differences:

- **It doesn't grow.** A card's root filesystem grows to fill the card on
  the first boot. An image stays the size it was written, about
  1.3 GB, so it has less room for software than a card.
- **Shut down before you power off.** The core holds the last few writes
  for a moment before they reach the image, so switching the MiSTer off or
  loading another core straight after saving something can lose it. Use
  `doas poweroff` first (see [The basics](/skinkmax-os/using/basics/#shutting-down)).
