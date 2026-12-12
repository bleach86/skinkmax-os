# Networking

The DE10-Nano's Ethernet is on the ARM side, so the network comes through
the MiSTer itself: a serial port to the ARM's UART, run by the MiSTer's
own PPP mode (the OSD's UART setting, which the core offers at one speed,
3,000,000). Skink Max takes the LAN's address .254 and the MiSTer is its
peer. Nothing is installed on the MiSTer's side.

**The serial port** at 0x1000_8000 comes from Skink 2's 16550 with
DesignWare APB UART's registers, so the kernel's `8250_dw` runs it. It has
FIFOs of 1 KB each way, real CTS and automatic flow control, and the ARM
side's rates: the divisor counts 100 MHz, as the ARM's own UART does, so
the link runs at 3.125 Mbaud. The MiSTer's pppd can't go faster.

**On Linux,** dinit's `pppd` service runs `pppd call mister`, which
brings the link up and keeps trying while the MiSTer isn't at PPP or the
link drops (`/etc/ppp/peers/mister`). Two kernel patches,
for `8250_dw`'s receive loop and PPP's async decoder, let the 70 MHz CPU
keep up with a full-speed stream. `pppfresh`, pppd's connect program, ends
any link the MiSTer still has before a new one starts, as the MiSTer's
`dhcpcd` otherwise breaks the link on reconnecting. At shutdown, the
`ppp-hangup` service ends every program but pppd first, so an SSH session
closes cleanly before the link goes down. SSH is OpenSSH.
