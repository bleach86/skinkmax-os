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

Download `skinkmax-DATE.img.xz` from the newest release on
[the releases page](https://github.com/bleach86/skinkmax-os/releases/latest).
`SHA256SUMS` beside it has its checksum, and `packages.txt` lists what's
on it. A card keeps itself up to date (`doas apk update`, then
`doas apk upgrade`), so an older image is fine to start from.

To build one yourself, see [The card image](../building/card-image.md).

## Writing it

Write the image to the whole card with any imaging tool: balenaEtcher or
Raspberry Pi Imager ("Use custom") take the `.img.xz` as it is. Or on
Linux:

```
xz -dc skinkmax-DATE.img.xz | dd of=/dev/sdX bs=4M conv=fsync status=progress
```

where `/dev/sdX` is the card, not a partition on it. Writing replaces
everything on the card.

## Or a card image from the OSD

With no SD slot, or to try a card without writing one, uncompress the
image (7-Zip on Windows, `xz -d` elsewhere), put the `.img` in
`games/SkinkMax` on the MiSTer's SD card, and pick it in the core's OSD
under **Mount SD card image**. It's used in place of the slot's card until it's ejected
(Backspace in the file browser), and the MiSTer mounts it again the next
time the core loads. Mounting or ejecting restarts Skink Max.

The image is written as Skink Max writes to it. What the core still holds
is lost if the power goes, or another core loads, in the moment after a
write.
