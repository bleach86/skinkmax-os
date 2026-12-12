# Input

**The keyboard.** MiSTer's framework can present its keyboard to a core as a
PS/2 keyboard on two wires, and Main_MiSTer then answers the commands a PC
sends one: reset, its ID, the LEDs. Skink Max's port is a PS/2 host on those
wires, with the registers of Intel's (Altera's) University Program PS/2 core.
So Linux's `altera_ps2` runs the port, and `atkbd` runs the keyboard as it
would a PC's: scancode set 2, key repeat in the kernel, the LEDs. The wires
run at 14 kHz, inside PS/2's 10 to 16.7 kHz.

| Offset | Register | Contents                                                                                 |
| ------ | -------- | ---------------------------------------------------------------------------------------- |
| 0x00   | DATA     | read: the oldest byte received (taken), and how many were waiting; write: a byte to send |
| 0x04   | CONTROL  | interrupt while bytes are waiting; bytes waiting; a byte couldn't be sent                |

Two things in the port come from testing it against MiSTer's own keyboard in
the simulator:

- **A byte cut off partway is dropped after 200 µs** without a clock edge.
  Without that, a port coming out of a reset in the middle of a byte stayed
  out of step for good.
- **The data line held low means nothing by itself.** MiSTer's keyboard
  leaves it low from power-up until it first sends, so a port that waited
  for it to go high never sent a command, and Linux's keyboard probe would
  have failed. The port waits instead for 100 µs with no falling edge on it.

**The mouse and the pads** come from `hps_io` as values, not as PS/2 bytes,
which keeps the wheel and the extra buttons: MiSTer's own PS/2 mouse is the
plain three-button kind. The driver is ours.

- **The mouse:** movement and wheel clicks since the last read (which clears
  them), the left, right and middle buttons, and five more.
- **Six pads,** MiSTer's six players, each always there, so player 1 is
  always the first pad. The core names the buttons in the OSD as a SNES pad
  does, and the driver maps them by position to Linux's gamepad layout:

  | Pad           | Linux                     |
  | ------------- | ------------------------- |
  | A (right)     | `BTN_EAST`                |
  | B (bottom)    | `BTN_SOUTH`               |
  | X (top)       | `BTN_NORTH`               |
  | Y (left)      | `BTN_WEST`                |
  | L, R          | `BTN_TL`, `BTN_TR`        |
  | Select, Start | `BTN_SELECT`, `BTN_START` |
  | d-pad         | `ABS_HAT0X`, `ABS_HAT0Y`  |
  | left stick    | `ABS_X`, `ABS_Y`          |
  | right stick   | `ABS_RX`, `ABS_RY`        |

  The sticks run from -128 to 127. On a pad without sticks, MiSTer sends the
  d-pad on the left stick's axes as well, so programs see it both ways.

| Offset    | Register | Contents                                                                          |
| --------- | -------- | --------------------------------------------------------------------------------- |
| 0x00      | MOUSE    | movement right and up, wheel clicks (taken by the read), buttons                  |
| 0x08      | STATUS   | the mouse has changed; each pad has changed since it was read                     |
| 0x10      | IE       | interrupt for the mouse, for the pads                                             |
| 0x40–0x68 | PAD0–5   | the buttons as the OSD's J1 line numbers them; the left and right sticks, X and Y |
