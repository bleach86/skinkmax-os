# Installing and updating software

Skink Max runs [Chimera Linux](https://chimera-linux.org)'s userland, and
its packages come from two places:

- **Chimera Linux's own repositories**, for nearly everything: more than
  11,000 packages for RISC-V.
- **Skink Max's repository**, for what Skink Max adds: its kernel and
  firmware, its base settings, its setup tool, and a few programs Chimera
  doesn't have.

Both are set up on the card, and both are signed.

## Updating

```
doas apk update
doas apk upgrade
```

That's all an update ever is: the kernel, the firmware and the settings
come as packages too. A new kernel takes effect at the next reboot.
skinkmax-config's **Update** does the same.

## Installing

```
doas apk add tcc
```

Packages install by name, from either repository. To find one:

```
apk search name
```

To remove one:

```
doas apk del name
```

## What Skink Max adds

In Skink Max's repository, installed on every card:

| Package           | What it is                                              |
| ----------------- | ------------------------------------------------------- |
| linux-skinkmax    | the kernel, with Skink Max's drivers                     |
| opensbi-skinkmax  | the firmware the kernel runs on                          |
| base-skinkmax     | the network link, the boot file, Skink Max's defaults   |
| skinkmax-config   | the setup tool                                          |
| coreutils, grep, sed | GNU's, in place of Chimera's BSD tools               |
| bash              | the shell for users and root                            |
| opendoas, doas-sudo-shim | `doas` without PAM, and `sudo` that runs it      |

And to install when you want them:

| Package          | What it is                                                  |
| ---------------- | ----------------------------------------------------------- |
| fbdoom           | Doom, with the shareware episode                            |
| duke3d           | Duke Nukem 3D (JFDuke3D), with the shareware episode        |
| rott             | Rise of the Triad (Taradino), with the shareware episode    |
| opentyrian       | Tyrian 2.1 (OpenTyrian); its data downloaded as it installs |
| abuse            | Abuse; its sound and music downloaded as it installs        |
| skinkmax-desktop | X.Org with IceWM: see [The desktop](desktop.md)             |
| ace-of-penguins  | card games, for [the desktop](desktop.md#card-games)        |
| tcc              | the Tiny C Compiler                                         |
| micropython      | Python for small machines                                   |
| mawk             | Thomas Dickey's AWK, as `mawk`                              |
| alsa-tools       | `sbiload`, which loads instruments into the OPL3            |

### Why bash and opendoas are pinned

Chimera has packages called `bash` and `opendoas` too. Skink Max's are
built differently (doas without PAM, which Skink Max doesn't have), so its
repository's `main` section is tagged, and those two are installed as
`bash@skinkmax` and `opendoas@skinkmax`. That keeps an upgrade from
swapping them for Chimera's. Everything else installs by its plain name.

## Where the repositories are set

In `/usr/lib/apk/repositories.d/`. Skink Max's is
`21-repo-skinkmax.list`, which comes with base-skinkmax. Repositories of
your own go in `/etc/apk/repositories.d/`.
