# Measurements

Measured on the hardware as each part came up, and since. The pages for
each part have more.

## Bring-up

Skink Max was brought up in five steps:

1. CPU, boot ROM and DDR3 on the MiSTer, running CoreMark from block RAM and
   then from DDR3, plus a memory latency test. This gave the real clock and
   the real cost of a cache miss (see [Memory](memory.md)).
2. The framebuffer in the SDRAM, drawn by bare-metal code (see
   [Video](video.md)).
3. CLINT, PLIC, OpenSBI and the kernel, with its console on the
   framebuffer.
4. The card, and a root filesystem on it.
5. Input, sound and the clock.

### Step 3

On the hardware:

| Measure                                      | Result                                        |
| -------------------------------------------- | --------------------------------------------- |
| PLIC test (bare metal, the vblank as source) | every check right; 60 interrupts in 60 frames |
| Kernel start to `Run /init`                  | 0.36 s                                        |
| Kernel image                                 | 3.1 MB, test init included                    |
| Memory free to Linux                         | 252,884 KB of 262,080 KB                      |
| `sleep(1)` from userland                     | 1001 ms                                       |

The kernel's own log shows the PLIC's driver mapping 31 interrupts over the
two contexts, and `simple-framebuffer` taking over the screen at 0.21 s.

### Step 4

On the hardware, with a 16 GB SDHC card:

| Measure                                         | Result                                      |
| ----------------------------------------------- | ------------------------------------------- |
| Engine test (bare metal, against the byte path) | every check right                           |
| Kernel start to the root mounted from the card  | 0.64 s                                      |
| Reading an 8 MiB file on ext4                   | 1,779 KB/s                                  |
| Reading the card, 256 KB requests               | 1,871 KB/s                                  |
| Reading the card, 512-byte requests             | 1.6 ms each                                 |
| Writing 4 MiB on ext4, `fsync`, read back       | 1,029 KB/s, read back right                 |
| The card's wait before a read's first block     | 0.71–0.82 ms                                |
| The boot loader reading `SKINKMAX.BIN` (5.7 MB) | 12.0 s, 471 KB/s (480–595 KB/s at 11.7 MHz) |

A small read costs mostly the card's own wait before its first block, so
small requests stay slow whatever the host does. The boot loader showed it:
it then read one block per command, so each block waited about 0.7 ms, and
its speed hardly changed when SCK went from 11.7 to 17.5 MHz. It now reads
a run of blocks per command (see [Booting](booting.md)), which loads
much faster; the new time hasn't been measured.


### Step 5

On the hardware:

| Measure                                                 | Result                                                                    |
| ------------------------------------------------------- | ------------------------------------------------------------------------- |
| Device test (bare metal; in the simulator too)          | every check right                                                         |
| The clock against mtime, over 1 ms                      | 1,001,029 ns counted; 1,000,614–1,001,442 by mtime, the reads' own spread |
| Keyboard start-up, answered by Main_MiSTer              | reset FA AA, ID FA AB 83, LEDs FA FA; no send errors                      |
| The sound's rate over 10 s                              | 480,000 frames in 699,999,035 ticks of 70 MHz, against 700,000,000        |
| 5 s of a tone through ALSA, first write to end of drain | 5,014 ms, no underruns                                                    |
| Keys, mouse buttons, wheel, d-pad, pad buttons in Linux | all through evdev                                                         |
| Kernel image                                            | 3.85 MB                                                                   |

Not yet tested on the board: the analog sticks (the pad used has none), the
mouse's extra buttons, and which way the wheel counts. The wheel's sign
follows MiSTer's source and the kernel's `mousedev`.

## Programs

On the Chimera Linux base, December 2026:

| Measure                                                   | Result                              |
| --------------------------------------------------------- | ----------------------------------- |
| Doom, `fbdoom -timedemo demo1`                            | 35.25 fps (5,026 tics in 4,990)     |
| Rise of the Triad, demos, seconds 65–185 (`ROTT_BENCH`)   | 33.73, 33.63 fps (two runs)         |
| Tyrian, first demo, seconds 45–145 (`TYRIAN_BENCH`)       | 34.78 fps (3,478 frames in 100 s)   |
| Abuse, ten seconds of play (`ABUSE_FPS`)                  | 15.07 fps (151 frames in 10.02 s)   |
| Raw card read, `dd` of 64 MiB from `/dev/mmcblk0`         | 2.28 MB/s                           |
| HTTPS download over PPP, 2.7 MB (`wget`)                  | 257 KB/s                            |
| SSH over PPP, 16 MB up, AES-128-GCM / ChaCha20-Poly1305   | 273 / 257 KB/s, board CPU 57% / 60% |
| SSH over PPP, 16 MB down, AES-128-GCM / ChaCha20-Poly1305 | 229 / 228 KB/s, board CPU 86% / 92% |

Doom's game runs at 35 tics a second, so a timedemo at 35 fps or more is
full speed. Rise of the Triad's runs at 35 too. Its demos start about a
minute in, after the title and credits, so its count starts at 65 seconds.
Tyrian's game runs a frame every two ticks of a 69.57 Hz timer, 34.8 fps.
Run with `--no-xmas` and left alone, its title screen plays the first demo
from 43 seconds in, so its count starts at 45.
Abuse's game runs at 15 frames a second. Its menu would play demos, but
the released data lacks the levels they replay, so its count is of
someone playing.
