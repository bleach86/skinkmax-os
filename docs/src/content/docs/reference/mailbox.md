---
title: "The mailbox"
---

64 KB at 0x1FF0_0000, shared with the MiSTer's ARM side: the same bytes
are at 0x1FF0_0000 in its DDR3. The MiSTer's main program reads and writes
them, and through them it carries [Ethernet](/skinkmax-os/getting-started/ethernet/)
frames and [the shared folder](/skinkmax-os/using/files/#the-misters-shared-folder)'s
messages. The core has it from 20261222 on, and the main program from its
unstable nightly of 2026-12-23.

**Linux:** `skinkmax_eth` (`skinkmax,eth`), which gives `eth0`, and
`skinkmax_share`, a 9P transport, `trans=skinkmax`, for v9fs. Their
sources are in `user/linux-skinkmax/files/drivers` in
[the packages](/skinkmax-os/building/packages/); the main program's side
is in `support/skinkmax` in
[Main_MiSTer](https://github.com/MiSTer-devel/Main_MiSTer).

The CPU sees it uncached, at any width. Nothing in it interrupts the CPU:
look at it with a timer.

## Whether it's there

On a core before it, an access to the mailbox faults. Read the version
in bits 63–56 of the 64-bit word at 0x1000_6008 first (see
[the Sound Blaster 16](/skinkmax-os/reference/sound-blaster/#whether-the-card-is-there)):
2 or more has the mailbox.

A main program without Skink Max's bridge never answers: give it a few
seconds, then take it as not there.

## The words

The words are 64-bit, little-endian. Each side writes only its own and
reads the other's. Write them as whole 64-bit words. The counts run on
and never go back to zero; a ring's slot is its count modulo its slots.

| Offset | Size | What |
| ------ | ---- | ---- |
| 0x0000 | 0x48 | the network's words |
| 0x1000 | 8 × 2 KB | frames sent |
| 0x5000 | 16 × 2 KB | frames received |
| 0xD000 | 0x48 | the shared folder's words |

## The network

| Offset | Whose | What |
| ------ | ----- | ---- |
| 0x00 | Skink Max's | `SKMETH01` (0x534B_4D45_5448_3031), written last; 0 while the network is down |
| 0x08 | Skink Max's | the generation, new at every start, in bits 31–0 |
| 0x10 | Skink Max's | frames sent |
| 0x18 | the main program's | frames sent it has taken |
| 0x20 | the main program's | frames received |
| 0x28 | Skink Max's | frames received it has taken |
| 0x30 | Skink Max's | its MAC address: bit 63 set, then the six bytes, the first in bits 47–40 |
| 0x38 | the main program's | its answer: the generation in bits 31–0; bit 32 set while the port is open with a cable in |
| 0x40 | the main program's | a MAC address it suggests, as 0x30: 02:53:4D and the last three bytes of the MiSTer's own |

**To start,** write 0 to 0x00, zero 0x10 and 0x28, write the MAC address,
then a generation unlike the one in 0x38, and `SKMETH01` last. The main
program zeroes its counts and writes that generation into 0x38. Until it
does, the rings are nobody's.

**A slot** is 2 KB: a header word, two bytes of nothing, then the frame,
at slot offset 10, so the IP header after it falls on a whole word.
Bits 10–0 of the header are the frame's length, up to 1,518 bytes (a
VLAN-tagged frame, without its CRC). A frame received short is padded
to 60 bytes.

**To send,** while 0x10 less 0x18 is under 8: write the frame and then
its header into slot 0x10 mod 8, then add one to 0x10.

**To receive,** while 0x20 is ahead of 0x28: read slot 0x28 mod 16, then
add one to 0x28. A frame to a group or to everyone has bit 22 of its
header set, and bits 21–16 hold the top six bits of its destination's
CRC-32 (the CRC Ethernet uses, over the six bytes), so a program can
drop the groups it isn't in without reading the frame.

The main program sends a frame on to the port the core's OSD
**Ethernet** setting picks.

## The shared folder

The words at 0xD000 carry 9P2000.L messages, one at a time, through a
buffer in Skink Max's RAM, which the main program reads and writes past
its caches. Clean the buffer's lines from the cache before each message,
and invalidate them before reading the answer: see
[DMA and the caches](/skinkmax-os/reference/machine/#dma-and-the-caches).

| Offset | Whose | What |
| ------ | ----- | ---- |
| 0xD000 | Skink Max's | `SKM9P002` (0x534B_4D39_5030_3032), written last; 0 while nothing's mounted |
| 0xD008 | Skink Max's | the generation, new at every mount |
| 0xD010 | Skink Max's | messages sent |
| 0xD018 | the main program's | the generation it serves |
| 0xD020 | the main program's | messages answered |
| 0xD028 | Skink Max's | the buffer's physical address |
| 0xD030 | Skink Max's | its size, 16 KB to 1 MB, and the largest message |
| 0xD038 | Skink Max's | where in the buffer the message starts, 0 to 7 |
| 0xD040 | the main program's | where in the buffer its answer starts, 0 to 7 |

**To mount,** write 0 to 0xD000, zero 0xD010, write a new generation and
the buffer's address and size, then `SKM9P002`. Wait for 0xD018 to hold
the generation.

**To send a message,** put it in the buffer, write where it starts in
0xD038, then add one to 0xD010. The main program writes its answer over
it, where it says in 0xD040, then adds one to 0xD020.

**To unmount,** write 0 to 0xD000. The buffer is Skink Max's again when
the main program has zeroed 0xD018.

The main program serves the MiSTer's shared folder, the one ao486 and
Minimig share: `games/SkinkMax/shared`, or `shared_folder` in the
`[SkinkMax]` section of `MiSTer.ini`.
