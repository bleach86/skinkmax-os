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
  see [Ethernet](/skinkmax-os/getting-started/ethernet/).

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

For more speed on a wired MiSTer, see [Ethernet](/skinkmax-os/getting-started/ethernet/).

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
