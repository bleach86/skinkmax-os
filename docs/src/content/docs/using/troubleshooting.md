---
title: "Troubleshooting"
---

## The screen stays black when the core loads

The boot loader isn't there. Check that `boot1.rom` is in
`games/SkinkMax` on the MiSTer's SD card (see
[Setting it up](/skinkmax-os/getting-started/setting-up/#2-copy-the-core-and-the-boot-loader-to-the-mister)),
then load the core again.

## The boot loader stops with a message

It shows the reason in red, then **Boot failed.** Find the reason here:

| Message                                                                  | What to do                                                                 |
| ------------------------------------------------------------------------ | -------------------------------------------------------------------------- |
| No card in the I/O board's SD slot.                                      | Put the card in the I/O board's slot, or [use a card image](/skinkmax-os/getting-started/setting-up/#no-sd-slot-use-a-card-image). |
| The card won't run at 3.3 V. / The card wouldn't start.                  | Reseat the card. If it keeps happening, try another card.                  |
| The card has no partition table. / The card's first partition isn't FAT32. / SKINKMAX.BIN isn't on the card's first partition. | The card doesn't hold Skink Max. [Write it](/skinkmax-os/getting-started/setting-up/#1-write-the-card) again. |
| Can't read the card's block … / … ends early on the card.                | The card or its contents are damaged. Write it again, or use another card. |

## Text and pictures look jagged

Set a video filter in the MiSTer's OSD: see
[A smoother picture](/skinkmax-os/getting-started/setting-up/#a-smoother-picture).

## No network

- For the serial line, check the OSD: **UART mode** must be **PPP** (see
  [The network and SSH](/skinkmax-os/getting-started/network/)).
- Check the MiSTer itself is on the network.
- `ip addr show ppp0` on Skink Max should show an `inet` address. If it
  doesn't, wait half a minute: Skink Max keeps trying.
- For Ethernet, `ip addr show eth0` should show one. If there's no
  `eth0` at all, or `dmesg | grep skinkmax-eth` says the MiSTer's main
  program has no network for it, check the core and the main program are
  new enough (see [What it needs](/skinkmax-os/getting-started/ethernet/#what-it-needs));
  if it says the cable is out, plug the MiSTer in.

## Names don't resolve, but `ping 9.9.9.9` works

The name servers can't be reached from your network. Set your router's
address as the name server in [skinkmax-config](/skinkmax-os/using/settings/): Advanced
Options → DNS Servers.

## SSH says the host key has changed

You've written a new card, which made new keys. On your PC, forget the
old one:

```
ssh-keygen -R 192.168.1.254
```

## The time is wrong

Hours out: set the time zone in [skinkmax-config](/skinkmax-os/using/settings/),
Localisation Options → Timezone. Years out: Skink Max hasn't reached a time
server yet. Check [the network](#no-network); the time comes right soon
after it's up.

## Music plays, but there are no other sounds

The core is newer than the kernel. The Sound Blaster in cores from
20261219 on needs the `linux-skinkmax` package at 6.18.68-r2 or later;
with an older one, only the OPL3 and the Gravis Ultrasound are heard.
Upgrade and restart:

```
doas apk update
doas apk upgrade
doas reboot
```

## The sound device is busy

Another program has it: see
[One program at a time](/skinkmax-os/using/sound/#one-program-at-a-time).

## A game says permission denied

Your user isn't in the groups for sound, the screen and the input
devices. See [Users](/skinkmax-os/using/settings/#users), then log out and in again.

## Skink Max restarted by itself

Mounting or ejecting a card image in the OSD restarts it. So does the
OSD's **Reset**.

## Forgot your password

Another administrator can set a new one with `doas passwd yourname`. With
no other administrator, write the card again.
