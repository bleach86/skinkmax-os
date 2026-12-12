# Skink Max

Skink Max is a computer that runs on the [MiSTer FPGA](https://github.com/MiSTer-devel/Wiki_MiSTer/wiki):
a 64-bit RISC-V CPU with its own video, sound, card slot and input, running
the real Linux kernel. Its userland is [Chimera Linux](https://chimera-linux.org),
with a few packages of Skink Max's own.

- **Real software, built with stock tools.** The kernel is stock RISC-V
  Linux, the 6.18 long-term line. Programs are built with stock compilers
  against musl, so what's written for Linux and POSIX builds as it is.
- **Its own machine.** The hardware around the CPU (video, sound, the card,
  input) is Skink Max's own, with its own Linux drivers. Off-the-shelf
  parts are used only where Linux already drives them.
- **Self-contained.** Nothing is installed on the MiSTer's side. The core,
  a card and the MiSTer's stock settings are all it needs.
- **Updated like any Linux system.** `apk update` and `apk upgrade` bring
  everything up to date, the kernel included.

## At a glance

| Part     | What it is                                                                         |
| -------- | ---------------------------------------------------------------------------------- |
| CPU      | VexiiRiscv, RV64IMAFDC with an MMU, bit manipulation and AES, 70 MHz, 32 KB caches |
| Memory   | 456 MB of the DE10-Nano's DDR3; 128 MB SDRAM for video                             |
| Video    | 640×480 at 60 Hz; 8-, 16- and 32-bit pixels; 320×240 doubled                       |
| Sound    | 48 kHz stereo by DMA, and a YMF262 (OPL3) FM synthesiser                           |
| Storage  | the I/O board's SD card slot, or a card image from the OSD                         |
| Input    | the MiSTer's keyboard, mouse and six pads                                          |
| Network  | PPP through the MiSTer's own UART PPP mode                                         |
| Software | Linux 6.18, Chimera Linux's userland, apk packages                                 |

## Where to start

- To run it: [What you need](getting-started/what-you-need.md), then
  [The card](getting-started/the-card.md).
- To see how it works: [The hardware](hardware/overview.md).
- To change it: [Building it](building/packages.md).
