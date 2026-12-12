# What you need

- **A MiSTer** with the 128 MB SDRAM board. The SDRAM holds the screen.
- **An I/O board with an SD card slot**, and an SD card of 2 GB or more.
  Without the slot, a card image works instead: see
  [The card](the-card.md).
- **The Skink Max core**, the newest `.rbf` file in
  [SkinkMax_MiSTer's releases folder](https://github.com/bleach86/SkinkMax_MiSTer/tree/skinkmax/releases),
  copied to the MiSTer like any other core (computer cores go in
  `_Computer`).
- **A keyboard.** A mouse and pads work too.
- **A network for the MiSTer**, if Skink Max should reach it: it goes
  through the MiSTer's own connection. See
  [Network and SSH](network-and-ssh.md).

Nothing is installed on the MiSTer itself, and its settings stay as they
are: everything Skink Max needs is in the core and on its card.
