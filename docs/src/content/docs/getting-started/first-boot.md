---
title: "First boot"
---

When the core loads, the boot loader shows the Skink Max picture and a
progress bar while it reads the system from the card. Then Linux starts
and its messages scroll past. The first boot takes a little longer than
later ones.

![The boot loader: the Skink Max picture, with a progress bar under it as it reads SKINKMAX.BIN from the card](../../../assets/boot-loader.png)

If the boot loader stops with a message in red instead, see
[Troubleshooting](/skinkmax-os/using/troubleshooting/#the-boot-loader-stops-with-a-message).

## The setup

The first boot asks a few questions before the login prompt. Use the
arrow keys, Tab and Enter.

![The first boot's welcome: the keyboard, the time zone and your user come next](../../../assets/first-boot.png)

1. **The keyboard layout.** `us` is the default.
2. **The time zone.** Pick your region, then your city. The MiSTer keeps
   its clock in local time, and Skink Max needs the zone to get the time
   right.
3. **Your user name:** lower-case letters, digits, `-` and `_`, starting
   with a letter.
4. **Your password,** typed twice. Nothing shows as you type it.

Before the questions, the root filesystem is grown to fill the whole
card. That happens by itself and needs no restart.

Everything you set here can be changed later with
[skinkmax-config](/skinkmax-os/using/settings/).

## Logging in

At the `login:` prompt, type your user name, then your password. You get a
`$` prompt: you're in.

Your user is the administrator. Commands that change the system run with
`doas` in front, which asks for your password:

```
doas apk upgrade
```

`sudo` works too and does the same thing. There's no root password and
you can't log in as root: your own password is the only one.

## Setting up without a screen

To set Skink Max up from another computer only, over SSH, add two files
to the card after writing it and before its first boot. The card's first
partition, named `SKINKMAX`, shows up as a drive on Windows, macOS and
Linux; put the files at the top of it.

- **`userconf.txt`**, one line: your user name, a colon, and your password
  scrambled (hashed). Make the hash on Linux or macOS with:

  ```
  openssl passwd -6
  ```

  which asks for the password and prints a line starting `$6$`. The file's
  line looks like `ann:$6$rBoByrWRKMY1EHFy$ho.LISnfm83CL...`.

- **`authorized_keys`**, optional: your SSH public key, the contents of
  `~/.ssh/id_ed25519.pub` (or `id_rsa.pub`) on your computer, to log in
  without a password.

The first boot then makes your user from `userconf.txt` without asking
anything, installs the key, and deletes both files from the card. The
keyboard layout stays `us` and the time zone UTC; set them later in
[skinkmax-config](/skinkmax-os/using/settings/). Give it a minute or two and log
in over SSH: see [The network and SSH](/skinkmax-os/getting-started/network/).

## Next

[The network and SSH](/skinkmax-os/getting-started/network/), then
[The basics](/skinkmax-os/using/basics/).
