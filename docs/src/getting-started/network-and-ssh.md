# Network and SSH

The DE10-Nano's network port belongs to the MiSTer, so Skink Max reaches
the network through it: a serial link to the MiSTer, carrying PPP. The
MiSTer's own UART PPP mode runs its end, so nothing is installed on it.

## Turning it on

In the Skink Max core's OSD, set the **UART** mode to **PPP**. The MiSTer
remembers it for the core.

Skink Max connects by itself, at boot and whenever the link drops. It
takes the address ending in `.254` on the MiSTer's network (on
`192.168.1.x`, that's `192.168.1.254`), and the MiSTer answers for it, so
other computers on the network reach it directly.

Check it with:

```
ip addr show ppp0
ping -c 3 chimera-linux.org
```

The link runs at about 250 KB/s each way.

## Name servers

The MiSTer's PPP doesn't pass on name servers, so Skink Max starts with
Quad9 (`9.9.9.9`) and Cloudflare (`1.1.1.1`) in `/etc/resolv.conf`. To use
others, such as your router, change them in
[skinkmax-config](../using/skinkmax-config.md) (Advanced Options → DNS
Servers).

## SSH

The SSH server (OpenSSH) is on from the start. From another computer:

```
ssh you@192.168.1.254
```

with your own user and your network's address. Root can't log in with a
password (it has none).

To log in with a key, put its public half in `~/.ssh/authorized_keys` on
Skink Max, or use `ssh-copy-id` from the other computer. Before the first
boot, `authorized_keys` on the card's FAT partition does it (see
[Without a screen](first-boot.md#without-a-screen)). The permissions
must be:

```
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

with both owned by the user. `scp` and `sftp` work too.

To turn the server off, use skinkmax-config: Interface Options → SSH.
