---
title: "Settings: skinkmax-config"
---

`skinkmax-config` changes Skink Max's settings from a menu. If you've used
a Raspberry Pi, it's raspi-config, with the same menus.

```
doas skinkmax-config
```

Move with the arrow keys, choose with Enter, and use Tab to reach
`<Select>`, `<Back>` and `<Finish>`.

![skinkmax-config's main menu: System, Interface, Localisation and Advanced Options, Update and About](../../../assets/skinkmax-config.png)

| Menu                 | Item              | Changes                                                |
| -------------------- | ----------------- | ------------------------------------------------------ |
| System Options       | Password          | your password                                          |
|                      | Add User          | adds another user, an administrator or not             |
|                      | Hostname          | Skink Max's name on the network                        |
| Interface Options    | SSH               | the SSH server, on or off                              |
| Localisation Options | Timezone          | the time zone                                          |
|                      | Keyboard          | the keyboard layout                                    |
| Advanced Options     | Expand Filesystem | grows the root filesystem to fill the card             |
|                      | DNS Servers       | the name servers                                       |
| Update               |                   | updates all software, as `apk update` and `apk upgrade` |

## Users

**Add User** makes the user with a home folder and puts them in the
groups that can play sound, use the screen and read the mouse and pads,
so they can play the games and start the desktop. An administrator can
also use `doas`.

If you add a user another way, such as `useradd`, give them those groups
yourself:

```
doas usermod -aG audio,video,input name
```

and `wheel` as well to make them an administrator.

## Expand Filesystem

The first boot already did this. Use it after copying Skink Max to a
bigger card: it takes effect after a reboot.

## From a script

Each setting can be made without the menus, for example:

```
doas skinkmax-config nonint do_hostname mybox
```
