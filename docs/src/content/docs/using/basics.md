---
title: "The basics"
---

Skink Max is a Linux system without a desktop by default: you work at a
text console, as on a server or a Raspberry Pi running Raspberry Pi OS
Lite. If you've used a Linux command line before, it works as you'd
expect. If you'd rather have windows, see [The desktop](/skinkmax-os/using/desktop/).

## Consoles

There are six consoles, each with its own login. Switch between them with
**Alt+F1** to **Alt+F6**. That's handy for running a game on one while
reading something on another.

The MiSTer's own key, **F12**, still opens the OSD.

## Running things as the administrator

Your own user can't change the system. For that, put `doas` in front of
the command; it asks for your password:

```
doas apk add tcc
doas nano /etc/hostname
```

`sudo` does the same, for habit's sake. To stay root for a while,
`doas -s`; type `exit` to come back.

## What's on it

The card comes with what you need to find your way around and edit files:

| To                         | Use                                                      |
| -------------------------- | -------------------------------------------------------- |
| edit a file                | `nano` (simple), `vim` (or `vi`)                         |
| read a long file or output | `less`                                                   |
| see what's running         | `htop`, or `top`                                         |
| see the system at a glance | `fastfetch`                                              |
| unpack archives            | `tar`, `bsdtar` (also opens `.zip`), `xz`, `bzip2`, `zstd` |
| make, build                | `make`; compilers are packages: see [Software](/skinkmax-os/using/software/) |
| play sound, set the volume | `aplay`, `alsamixer`: see [Sound](/skinkmax-os/using/sound/)              |

Everything else is a package away: see
[Installing and updating software](/skinkmax-os/using/software/).

**Manual pages** aren't installed at first, to save room. To have them,
for everything installed now and later:

```
doas apk add base-man
```

then `man less`, `man apk` and so on.

## Your files

Your home folder is `/home/` and your user name, `~` for short. It's
yours to fill. The card's root filesystem holds everything else, and the
first boot grew it to fill the card. To see how much room is left:

```
df -h /
```

The card's small first partition, mounted at `/boot`, holds the system
Skink Max boots from, and space for files to take to and from other
computers: see [Moving files](/skinkmax-os/using/files/).

## The date and time

Skink Max gets the time from the internet as soon as the network is up.
Until then it has the MiSTer's time from when the core loaded, which can be
years out if the MiSTer didn't know the time yet.

If it's off by whole hours, the time zone is wrong: set it in
[skinkmax-config](/skinkmax-os/using/settings/), Localisation Options →
Timezone.

## Shutting down

```
doas poweroff
```

Wait until the messages on the screen stop, then load another core or
switch off. `doas reboot` restarts Skink Max instead.

Shutting down first matters: Linux keeps recent writes in memory for a few
seconds before they reach the card, and switching off before then can
lose them or damage the filesystem. The OSD's **Reset** restarts the
machine the same abrupt way, so use it only when Skink Max has stopped
responding.
