# The card image

`card/` in skinkmax-os builds a whole card image, `card/build/card.img`,
on a Linux PC, without root and without the board. CI builds the
published images the same way. apk installs the
system's packages from Chimera's repositories and Skink Max's, running
every package's scripts as on a real install: the RISC-V programs among
them run through qemu-user.

## What it needs

- `qemu-user-static`, with its binfmt_misc entry for riscv64
- `uidmap` (`newuidmap`), and a range of subordinate IDs for your user in
  `/etc/subuid` and `/etc/subgid`
- `mtools`, `dosfstools`, `fdisk` and `e2fsprogs`
- Chimera's `apk`: by default a cports build root's (`~/chimera-build`,
  or `CHIMERA_ROOT`), or set `APK` to Chimera's static one,
  `apk-x86_64.static` from <https://repo.chimera-linux.org/apk/latest/>
- Skink Max's packages: by default those skinkmax-cports built on this PC
  (`~/projects/skinkmax-cports`, or `CPORTS`), or set `SKINKMAX_REPO` to
  the published ones

## Building

```
cd card
make
```

or, from the published packages and nothing else of yours:

```
make APK=/path/to/apk-x86_64.static \
     SKINKMAX_REPO=https://bleach86.github.io/skinkmax-packages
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
Beside the image, `card/build/packages.txt` lists every package on it.

## Published images

The **Card image** workflow (`.github/workflows/card.yml`) builds the card
on GitHub from the published packages, with Chimera's static `apk`. Run by
hand (Actions → Card image → Run workflow), it publishes a release tagged
`card-YEAR-MONTH-DAY`, holding `skinkmax-DATE.img.xz`, `packages.txt` and
`SHA256SUMS`. A push to `main` that changes `card/` or `tools/mkcard.sh`
only builds it, to check it still builds.

Publish a new image after a change a new card needs, such as the card's
own settings, or when upgrading from an old image has grown long. Cards
already written upgrade with apk.
