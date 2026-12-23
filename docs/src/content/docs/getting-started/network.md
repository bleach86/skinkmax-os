---
title: "The network and SSH"
---

The network port belongs to the MiSTer, so Skink Max goes through it, in
one of two ways:

- **Over the serial line (PPP).** The core links Skink Max to the MiSTer
  over a serial line, and the MiSTer passes its traffic on. It works on
  every MiSTer, wired or Wi-Fi, with nothing to install, at about
  250 KB/s.
- **Through the MiSTer's Ethernet port.** Skink Max gets a network card
  of its own, through the MiSTer's cable, at several MB/s. It needs a
  wired MiSTer and, for now, a test build of the MiSTer's main program:
  see [Ethernet](#ethernet).

You can have both on at once: Skink Max then uses the Ethernet port and
keeps the serial line as well.

## Turning on PPP

1. Open the OSD (F12) in the Skink Max core.
2. Set **UART mode** to **PPP**.

The MiSTer remembers this for the core, so it's once only. Skink Max
connects by itself within a few seconds, at every boot, and again if the
link drops.

Skink Max takes the address ending in `.254` on the MiSTer's network: if
the MiSTer is at `192.168.1.20`, Skink Max is `192.168.1.254`. Other
computers on the network reach it there.

To check it's up, on Skink Max:

```
ip addr show ppp0
ping -c 3 chimera-linux.org
```

`ip addr` shows the address on its `inet` line. The link carries about
250 KB/s each way: fine for installing packages and logging in, slow for
big downloads.

Make sure nothing else on your network already uses the `.254` address.

## Ethernet

Skink Max can use the MiSTer's Ethernet port as its own network card:
your router sees it as one more computer and gives it an address. It
carries about 3 to 5 MB/s, or around 600 KB/s over SSH, where the
serial line manages 250 KB/s.

### What it needs

- **The MiSTer on a cable.** Skink Max can't share the MiSTer's Wi-Fi.
- **The core from 2026-12-22 or newer.** `SkinkMax_20261222.rbf` is on
  [its release page](https://github.com/MiSTer-devel/SkinkMax_MiSTer/releases/tag/core-2026-12-22);
  copy it into `_Computer` on the MiSTer's SD card.
- **An unstable nightly of the MiSTer's main program, from 2026-12-23 or
  newer.** The stable main program doesn't have Skink Max's Ethernet yet.
  See [Installing the unstable nightly](#installing-the-unstable-nightly).

Skink Max's own side comes with its updates: on a card written from an
older release, run `doas apk update` and `doas apk upgrade`, then
restart Skink Max.

### Installing the unstable nightly

The MiSTer's main program is the file `MiSTer` at the top of its SD card.
To swap in the nightly:

1. Download the newest `MiSTer_unstable_DATE_xxxxxx` from the
   [unstable builds page](https://github.com/MiSTer-unstable-nightlies/Main_MiSTer/releases/tag/unstable-builds).
   It needs to be dated 20261223 or later.
2. On the MiSTer's SD card, rename `MiSTer` to `MiSTer.stable`, so you
   can go back to it.
3. Copy the download there and name it `MiSTer`, with no extension.
4. Restart the MiSTer.

If an update later puts a stable main program back before a stable
release has Skink Max's Ethernet and
[shared folder](/skinkmax-os/using/files/#the-misters-shared-folder),
they stop working: install the nightly again the same way.

### Turning it on

There's nothing to set: with all three in place, Skink Max finds the port
when it boots and asks your router for an address. To see it, on Skink
Max:

```
ip addr show eth0
```

The address is on the `inet` line; your router's list of devices shows it
too. Use that address for SSH. The `.254` one works as well while PPP is
on.

The core's OSD has an **Ethernet** setting for when the default isn't
right:

| Setting           | Does                                                           |
| ----------------- | -------------------------------------------------------------- |
| **eth0**          | the MiSTer's own Ethernet port (the default)                   |
| **Off**           | no Ethernet for Skink Max                                      |
| **eth1**          | a second port, such as a USB Ethernet adapter on the MiSTer    |
| **MACVLAN**, **TAP** | the same choices as the Minimig core's Ethernet, for networks that need them |

## SSH

SSH is on from the start. From your PC, with your user name and your
network's address:

```
ssh ann@192.168.1.254
```

Windows 10 and 11 have `ssh` in PowerShell and the Command Prompt; macOS
and Linux have it in their terminal. The first time, `ssh` asks you to
confirm Skink Max's key: type `yes`.

**Logging in with a key** instead of a password: from your PC,

```
ssh-copy-id ann@192.168.1.254
```

or add your public key to `~/.ssh/authorized_keys` on Skink Max yourself.

**Copying files** works with `scp` and `sftp`, and with any program that
speaks SFTP, such as WinSCP or FileZilla. See
[Moving files](/skinkmax-os/using/files/).

To turn the SSH server off, use [skinkmax-config](/skinkmax-os/using/settings/):
Interface Options → SSH.

## Name servers

Skink Max looks names up with Quad9 (`9.9.9.9`) and Cloudflare
(`1.1.1.1`). To use your router or others instead, change them in
skinkmax-config: Advanced Options → DNS Servers.
