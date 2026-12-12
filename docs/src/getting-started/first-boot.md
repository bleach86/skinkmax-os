# First boot

Load the Skink Max core with the card in the slot. The boot loader shows
the skink and a progress bar while it reads `SKINKMAX.BIN`, then the
kernel's messages scroll past.

## The setup

On the first boot only, before the login prompt, Skink Max first grows the
root filesystem to fill the card (no reboot needed). On a card image
mounted from the MiSTer's own storage there's nothing past the image's
end, so this step does nothing. Then it asks for:

1. **The keyboard's layout.** `us` is the default.
2. **The time zone.** The MiSTer sends its clock in local time, and the
   zone tells Linux which.
3. **Your user:** a name (lower-case letters, digits, `-` and `_`), then
   its password, typed twice.

Your user is the administrator: it runs commands as root with `doas` (or
`sudo`, which runs `doas`):

```
doas apk upgrade
```

`root` has no password, so nobody can log in as root, at the screen or
over SSH. That's on purpose, as on Raspberry Pi OS: there's no default
password to forget to change, and your own password is the only one.

Then the login prompt comes up. Log in as your user.

## Without a screen

To set Skink Max up without a keyboard and screen, put two files on the
card's FAT partition (see [The card](the-card.md)) before the first boot,
from any computer:

- **`userconf.txt`**, one line: your user's name, a colon, and its password
  hashed. Make the hash on Linux or macOS with:

  ```
  openssl passwd -6
  ```

  which asks for the password and prints the hash. The line looks like
  `ann:$6$...`.

- **`authorized_keys`**, your SSH public key (from `~/.ssh/id_ed25519.pub`
  on your computer), if you want to log in with a key.

The first boot makes the user from `userconf.txt`, installs the key for it,
and deletes both files, so the hash doesn't stay where any computer can
read it. Then SSH in: see [Network and SSH](network-and-ssh.md).

## Next

Run `doas skinkmax-config` for the rest: the host name, SSH, DNS servers
and more. See [skinkmax-config](../using/skinkmax-config.md).

## Shutting down

```
doas poweroff
```

or `doas reboot`. Then the core can be closed, or another one loaded.
