---
title: "Moving files"
---

Three ways to get files onto Skink Max and off it.

## Over the network

With [the network](/skinkmax-os/getting-started/network/) on, SSH copies files
both ways. From your PC:

```
scp game.wad ann@192.168.1.254:
scp ann@192.168.1.254:notes.txt .
```

The first copies `game.wad` into your home folder on Skink Max; the
second copies `notes.txt` from it to your PC. Add `-r` for folders.

For dragging and dropping, use an SFTP program on your PC (WinSCP,
FileZilla, Cyberduck, or your file manager's "connect to server" with
`sftp://192.168.1.254`), and log in with your user name and password.

Over the serial line (PPP) the link carries about 250 KB/s, so a 100 MB
file takes around seven minutes. Over [Ethernet](/skinkmax-os/getting-started/network/#ethernet)
SSH copies at about 600 KB/s, so under three minutes.

## The MiSTer's shared folder

Skink Max can see a folder on the MiSTer's own SD card, the same way the
ao486 and Minimig cores do. It's `games/SkinkMax/shared` on the MiSTer's
card and `/media/mister` on Skink Max. Put files there from your PC (the
MiSTer's card in your PC, or over the network as you usually copy to the
MiSTer) and Skink Max sees them at once; what Skink Max saves there your
PC sees the same way.

It needs the same as [Ethernet](/skinkmax-os/getting-started/network/#what-it-needs),
except the cable: the core from 2026-12-22 or newer and an unstable
nightly of the MiSTer's main program from 2026-12-23 or newer. Without
them `/media/mister` is empty.

On Skink Max it's an ordinary folder: copy, rename, delete, and open
files in place. Everyone on Skink Max can read and write it, with no
`doas`. It reads at about 2.8 MB/s and writes at about 1.3 MB/s.

```
cp /media/mister/game.wad ~
cp ~/notes.txt /media/mister/
```

The MiSTer makes `games/SkinkMax/shared` the first time Skink Max starts.
To use another folder, set `shared_folder` in a `[SkinkMax]` section of
`MiSTer.ini` (at the top of the MiSTer's card; make the file if there
isn't one). Give either a folder inside `games/SkinkMax` or a full path:

```
[SkinkMax]
shared_folder=/media/usb0/skinkmax
```

That one is a folder on a USB drive plugged into the MiSTer. The MiSTer
makes the folder if it isn't there. Reload the core afterwards. With a
USB drive, plug it in before loading the core.

## On the card

The card's first partition is FAT32, which every computer can read. Put
the card in your PC and it shows up as a drive named `SKINKMAX`; on Skink
Max it's the folder `/boot`. It has about 240 MB free.

So: switch Skink Max off with `doas poweroff`, take the card to your PC,
copy files onto that drive, put the card back and boot. The files are in
`/boot`. Writing there needs `doas`, so to take files off:

```
doas cp ~/notes.txt /boot/
```

Leave the files already there alone: they're the system Skink Max boots
(`SKINKMAX.BIN`, `SKINKMAX.PIC`, and the `vmlinux-` and `config-` files).
Deleting them stops the card from booting.
