# skinkmax-config

The setup tool: [raspi-config](https://github.com/RPi-Distro/raspi-config),
fitted to Skink Max, with the same menus and wording. Run it as the
administrator:

```
doas skinkmax-config
```

The first boot's setup (keyboard, time zone, your user) is part of it too:
see [First boot](../getting-started/first-boot.md).

| Menu                 | Item             | What it does                                                    |
| -------------------- | ---------------- | --------------------------------------------------------------- |
| System Options       | Password         | changes the password of the user running it                     |
|                      | Add User         | adds a user, an administrator or not                            |
|                      | Hostname         | the computer's name on the network                              |
| Interface Options    | SSH              | the SSH server on or off                                        |
| Localisation Options | Timezone         | the time zone                                                   |
|                      | Keyboard         | the keyboard's layout, loaded at every boot                     |
| Advanced Options     | Expand Filesystem | grows the root filesystem to fill the card                     |
|                      | DNS Servers      | the name servers                                                |
| Update               |                  | `apk update` and `apk upgrade`                                  |

## Add User

Makes the user with a home folder and bash, and adds them to `audio`,
`video` and `input`, so their programs can play sound, draw on the screen
and read the mouse and pads. An administrator is also in `wheel`, which
can run commands as root with `doas` (or `sudo`).

A user made some other way, with `useradd`, needs those groups added to
run the games:

```
doas usermod -aG audio,video,input name
```

## Expand Filesystem

The first boot already grows the root filesystem to fill the card. This
is for later, after copying the system to a bigger card: it grows the
partition to the end of the card, then the filesystem itself at the next
boot, while it's mounted. Reboot after it.

## Timezone

The MiSTer sends Skink Max its clock in local time, as a PC that also runs
Windows keeps it. The time zone tells Linux which local time that is, so
the system clock comes out right.

## Without the menus

Each setting can be made from a script:

```
skinkmax-config nonint do_hostname mybox
```

The `do_` names are the functions in `/usr/bin/skinkmax-config`.
