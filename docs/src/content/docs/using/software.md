---
title: "Installing and updating software"
---

Software comes as packages, installed with `apk`, Chimera Linux's package
manager. Packages come from two places, both set up on the card:

- **Chimera Linux's repositories:** more than 11,000 packages built for
  RISC-V. Most of what you'll install comes from here.
- **Skink Max's repository:** the kernel and the rest of what makes Skink
  Max work, and a few programs Chimera doesn't have, such as the games.

Installing needs the network: see [The network and SSH](/skinkmax-os/getting-started/network/).

## Updating

```
doas apk update
doas apk upgrade
```

`update` fetches the lists of what's available; `upgrade` installs every
newer version. That updates everything, the kernel included. A new kernel
takes effect at the next reboot.

A new kernel can need a newer core, and `apk` can't update the core: it
lives on the MiSTer's own SD card. After an upgrade, check
[SkinkMax_MiSTer's releases folder](https://github.com/MiSTer-devel/SkinkMax_MiSTer/tree/skinkmax/releases)
and, if there's a newer `SkinkMax_DATE.rbf`, put it in `_Computer` in
place of the old one, as in
[Setting up](/skinkmax-os/getting-started/setting-up/#2-copy-the-core-and-the-boot-loader-to-the-mister).
After putting in a newer core, upgrade the packages too.

## Installing and removing

To find a package:

```
apk search editor
```

To install one, and anything it needs:

```
doas apk add micro
```

To remove it, and whatever it brought in that nothing else needs:

```
doas apk del micro
```

`apk info` lists what's installed; `apk info -L name` lists the files a
package put on the system.

## Some packages worth knowing

From Chimera:

| Package           | What it is                                        |
| ----------------- | ------------------------------------------------- |
| `git`             | Git                                               |
| `python`          | Python 3                                          |
| `clang`           | a C and C++ compiler (several hundred MB)         |
| `tmux`            | several shells on one console, which survive SSH dropping |
| `links`           | a text web browser                                |
| `rsync`           | copying folders between computers                 |
| `base-man`        | manual pages                                      |

Skink Max's own:

| Package            | What it is                                                     |
| ------------------ | -------------------------------------------------------------- |
| `skinkmax-desktop` | a windowed desktop: see [The desktop](/skinkmax-os/using/desktop/)              |
| `keen1`, `keen2`, `keen3`, `keen4`, `keen5`, `keen6`, `wolf3d`, `fbdoom`, `freedoom`, `duke3d`, `rott`, `sw`, `heretic`, `hexen`, `strife`, `opentyrian`, `raptor`, `cosmo`, `xargon`, `abuse`, `cavestory`, `urquan`, `xu4`, `nethack`, `zork`, `curseofwar`, `solitaire-games`, `vanillatd`, `vanillara`, `scummvm` and its games | games: see [Games](/skinkmax-os/using/games/)    |
| `frotz`            | plays Zork and other text adventures: see [Games](/skinkmax-os/using/games/#zork-and-other-text-adventures) |
| `ace-of-penguins`  | card games for the desktop                                     |
| `tcc`              | the Tiny C Compiler: small, and compiles quickly               |
| `micropython`      | a small Python                                                 |
| `mawk`             | a fast AWK                                                     |
| `alsa-tools`       | `sbiload`, for playing MIDI on the OPL3: see [Sound](/skinkmax-os/using/sound/) |
| `kew`              | a music player: FLAC, MP3 and the rest, modules on the Gravis Ultrasound and AdLib music on the OPL3: see [Sound](/skinkmax-os/using/sound/#playing-music) |
| `adplay`           | plays AdLib music files on the OPL3: see [Sound](/skinkmax-os/using/sound/) |

## Packages that are part of Skink Max

These come on the card and keep Skink Max working. Leave them installed:

| Package                   | What it is                                      |
| ------------------------- | ----------------------------------------------- |
| `linux-skinkmax`          | the kernel                                      |
| `opensbi-skinkmax`        | the firmware the kernel runs on                 |
| `base-skinkmax`           | the network link, the time and Skink Max's settings |
| `font-terminus-skinkmax`  | the console's font                              |
| `skinkmax-config`         | the settings tool                               |
| `bash`, `opendoas`, `doas-sudo-shim` | the shell, `doas` and `sudo`         |
| `coreutils`, `grep`, `sed` | the GNU versions of these tools                |

`bash` and `opendoas` have namesakes in Chimera's repositories. Skink
Max's are installed as `bash@skinkmax` and `opendoas@skinkmax`, which is
how `apk` shows them, so an upgrade never swaps them for Chimera's.

## Adding a repository of your own

Make the folder `/etc/apk/repositories.d` and put a file in it ending in
`.list`, with the repository's address on a line. Its signing key goes in
`/etc/apk/keys`. Then `doas apk update`.
