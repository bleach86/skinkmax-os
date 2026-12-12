# The card image

`card/` in skinkmax-os builds a whole card image, `card/build/card.img`,
on a Linux PC, without root and without the board. apk installs the
system's packages from Chimera's repositories and Skink Max's, running
every package's scripts as on a real install: the RISC-V programs among
them run through qemu-user.

## What it needs

- `qemu-user-static`, with its binfmt_misc entry for riscv64
- `uidmap` (`newuidmap`), and a range of subordinate IDs for your user in
  `/etc/subuid` and `/etc/subgid`
- `mtools`, `dosfstools`, `fdisk` and `e2fsprogs`
- a cports build root, for Chimera's `apk` (`~/chimera-build`), and
  skinkmax-cports with its packages built (`~/projects/skinkmax-cports`);
  `CHIMERA_ROOT` and `CPORTS` point elsewhere

## Building

```
cd card
make
```

| File          | What it is                                                         |
| ------------- | ------------------------------------------------------------------ |
| `world`       | the packages on every card, one to a line                          |
| `fstab`       | the card's `/etc/fstab`                                            |
| `keys/`       | the keys the packages are checked against: Chimera's and Skink Max's |
| `mkroot.sh`   | installs the root, adds the card's own settings, makes the image   |

`mkroot.sh` runs in a user namespace of its own, as root in it, so files
get their real owners. After apk, it writes the card's own settings: the
host name; root with no password (`*`) and bash; SSH on at boot; and
`/etc/skinkmax-first-boot`, which makes the first boot run its setup
(`skinkmax-config --first-boot`, which removes it). Then
`tools/mkcard.sh` makes the image: the FAT partition from `/boot`'s files,
the ext4 partition from the root.

`make clean` removes the build, keeping its cache of downloaded packages.
