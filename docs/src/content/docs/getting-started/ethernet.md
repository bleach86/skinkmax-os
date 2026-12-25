---
title: "Ethernet"
---

Skink Max can use the MiSTer's Ethernet port as its own network card:
your router sees it as one more computer and gives it an address. It
carries about 3 to 5 MB/s, or around 600 KB/s over SSH, where the
[serial line](/skinkmax-os/getting-started/network/#turning-on-ppp)
manages 250 KB/s.

The same things also give Skink Max
[the MiSTer's shared folder](/skinkmax-os/using/files/#the-misters-shared-folder).

## What it needs

- **The MiSTer on a cable.** Skink Max can't share the MiSTer's Wi-Fi.
  (The shared folder works on Wi-Fi too.)
- **The core from 2026-12-22 or newer.** `SkinkMax_20261222.rbf` is on
  [its release page](https://github.com/MiSTer-devel/SkinkMax_MiSTer/releases/tag/core-2026-12-22);
  copy it into `_Computer` on the MiSTer's SD card.
- **An unstable nightly of the MiSTer's main program, from 2026-12-23 or
  newer.** The stable main program doesn't have Skink Max's Ethernet yet.
  See [Installing the unstable nightly](#installing-the-unstable-nightly).

Skink Max's own side comes with its updates: on a card written from an
older release, run `doas apk update` and `doas apk upgrade`, then
restart Skink Max.

## Installing the unstable nightly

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
release has Skink Max's Ethernet and shared folder, they stop working:
install the nightly again the same way.

## Turning it on

There's nothing to set: with all three in place, Skink Max finds the port
when it boots and asks your router for an address. To see it, on Skink
Max:

```
ip addr show eth0
```

The address is on the `inet` line; your router's list of devices shows it
too. Use that address for [SSH](/skinkmax-os/getting-started/network/#ssh).
The `.254` one works as well while PPP is on: with both on, Skink Max
uses the Ethernet port and keeps the serial line as well.

The core's OSD has an **Ethernet** setting for when the default isn't
right:

| Setting           | Does                                                           |
| ----------------- | -------------------------------------------------------------- |
| **eth0**          | the MiSTer's own Ethernet port (the default)                   |
| **Off**           | no Ethernet for Skink Max                                      |
| **eth1**          | a second port, such as a USB Ethernet adapter on the MiSTer    |
| **MACVLAN**, **TAP** | the same choices as the Minimig core's Ethernet, for networks that need them |
