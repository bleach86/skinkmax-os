---
title: "Moving files"
---

Two ways to get files onto Skink Max and off it.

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

The link carries about 250 KB/s, so a 100 MB file takes around seven
minutes.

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
