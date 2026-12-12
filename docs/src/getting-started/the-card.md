# The card

Skink Max boots from its own card, in the I/O board's SD slot. The card
has two partitions:

| Partition | Filesystem | Size    | On the running system | Holds                                       |
| --------- | ---------- | ------- | --------------------- | ------------------------------------------- |
| 1         | FAT32      | 256 MiB | `/boot`               | `SKINKMAX.BIN` (the system), the boot picture, room for your files |
| 2         | ext4       | 1 GiB   | `/`                   | everything else                             |

The root partition is 1 GiB so the image is quick to write. The
[first boot](first-boot.md) grows it to fill the card.

## Getting the image

Card images aren't published yet. Until they are, build one on a Linux PC:
see [The card image](../building/card-image.md). The result is
`card/build/card.img`.

## Writing it

Write `card.img` to the whole card with any imaging tool: balenaEtcher,
Raspberry Pi Imager ("Use custom"), or on Linux:

```
dd if=card.img of=/dev/sdX bs=4M conv=fsync status=progress
```

where `/dev/sdX` is the card, not a partition on it. Writing replaces
everything on the card.

## Or a card image from the OSD

With no SD slot, or to try a card without writing one, put `card.img` on
the MiSTer's SD card and pick it in the core's OSD under **Mount SD card
image**. It's used in place of the slot's card until it's ejected
(Backspace in the file browser), and the MiSTer mounts it again the next
time the core loads. Mounting or ejecting restarts Skink Max.

The image is written as Skink Max writes to it. What the core still holds
is lost if the power goes, or another core loads, in the moment after a
write.
