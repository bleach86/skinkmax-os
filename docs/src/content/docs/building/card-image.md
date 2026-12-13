---
title: "The card image"
---

`card/` in skinkmax-os builds a complete card image on a Linux PC, without
root and without a Skink Max: apk installs the packages into a new root
filesystem, running their install scripts through qemu-user, and the
image is made from that.

## What it needs

- `qemu-user-static`, with its binfmt_misc entry for riscv64
- `uidmap`, and a range of subordinate IDs for your user in `/etc/subuid`
  and `/etc/subgid` (most distributions add one when the user is made)
- `mtools`, `dosfstools`, `fdisk` and `e2fsprogs`
- Chimera's `apk`: Chimera's static build, `apk-x86_64.static` from
  <https://repo.chimera-linux.org/apk/latest/>, or a cports build root's
- Skink Max's packages: the published repository, or your own from
  skinkmax-cports

## Building it

From the published packages:

```
cd card
make APK=/path/to/apk-x86_64.static \
     SKINKMAX_REPO=https://bleach86.github.io/skinkmax-packages
```

Without those settings, `make` uses the apk in `~/chimera-build` (or
`CHIMERA_ROOT`) and the packages built in `~/projects/skinkmax-cports`
(or `CPORTS`).

The image is `card/build/card.img`, with `card/build/packages.txt`
listing every package on it. Write it to a card as in
[Setting it up](/skinkmax-os/getting-started/setting-up/). `make clean` removes
the build but keeps the downloaded packages.

## What goes on the card

| File        | What it is |
| ----------- | ---------- |
| `world`     | the packages on every card, one a line |
| `fstab`     | the card's `/etc/fstab` |
| `keys/`     | the keys the packages are checked against: Chimera's and Skink Max's |
| `mkroot.sh` | installs the root filesystem and adds the card's own settings |

The card's own settings, which `mkroot.sh` writes after installing: the
host name, root with no password, SSH on at boot, and the marker that
makes the first boot run its setup. `tools/mkcard.sh` then makes the
image: a 256 MiB FAT32 partition from `/boot`'s files and a 1 GiB ext4
partition from the rest.

To put a package on every new card, add it to `world`. Cards already
written don't change: on them it's `doas apk add`.

## Releases

The **Card image** workflow (`.github/workflows/card.yml`) builds the
image and the boot loader on GitHub from the published packages. Run by
hand (Actions → Card image → Run workflow), it publishes a release tagged
`card-YEAR-MONTH-DAY` with `skinkmax-DATE.zip`, `boot1.rom`,
`packages.txt` and `SHA256SUMS`. A push that changes `card/` or
`tools/mkcard.sh` only builds it, as a check.

A new release is only needed when something changes that `apk upgrade`
can't bring to a written card, such as the card's own settings or the
boot loader, or when the newest image has fallen far behind.
