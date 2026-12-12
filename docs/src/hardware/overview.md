# The hardware

Skink Max is a MiSTer core: a 64-bit RISC-V CPU, VexiiRiscv, with devices
of its own around it. The CPU and the interrupt controllers are standard
parts. The video, sound, card, input, clock, random numbers, serial port
and memory counters are Skink Max's own, each with its own registers and,
where Linux had none that fits, its own Linux driver.

These pages are the reference: what each part does, its registers, and the
measurements behind the choices.

## Devices

| Part           | Hardware                                                        | Linux driver                                   |
| -------------- | --------------------------------------------------------------- | ---------------------------------------------- |
| Video          | a framebuffer in the SDRAM, out through MiSTer's video path     | fbdev, ours, `skinkmax_fb`                     |
| Sound          | a ring in RAM played by DMA at 48 kHz stereo to MiSTer's audio  | ALSA, ours, `skinkmax-sound`                   |
| OPL3           | Yamaha's YMF262 FM synthesiser, mixed into the sound            | ours, `skinkmax_opl3`, the kernel's OPL3 synth |
| Card           | the I/O board's SD slot in SPI mode, with a card engine and DMA | ours, `skinkmax-sd`                            |
| Keyboard       | a PS/2 port, on the keyboard MiSTer emulates                    | the kernel's `altera_ps2` and `atkbd`          |
| Mouse and pads | MiSTer's mouse and six pads, from `hps_io`                      | evdev, ours, `skinkmax-input`                  |
| Clock          | MiSTer's time, sent once at load, counted on in nanoseconds     | the kernel's `rtc-goldfish`                    |
| Random numbers | ring oscillators, health-tested                                 | `hw_random`, ours, `skinkmax_rng`              |
| Serial port    | to the MiSTer's ARM side, for PPP                               | the kernel's `8250_dw`                         |

`simple-framebuffer`, already in the kernel, got a console working before
any driver of ours existed; `skinkmax_fb` has replaced it. The keyboard and the clock copy the
registers of parts Linux already drives, so the kernel's own drivers run
them: a driver of ours would do the same job. The card started on the kernel's `mmc_spi`
too, and moved to a driver of ours when the measurements showed why (see
[The card](card.md)). MiSTer's template hands the core only the slot's
SPI lines, so the card runs in SPI mode, one data line each way.

## The pages

- [The CPU](cpu.md): the core, its options, and how it was chosen
- [Memory](memory.md): the DDR3, the caches, the SDRAM for video
- [Address map](address-map.md): where each device is
- [Video](video.md), [Booting](booting.md), [The card](card.md),
  [Input](input.md), [Sound](sound.md), [The clock](clock.md),
  [Random numbers](random.md), [Networking](networking.md),
  [Memory counters](memory-counters.md)
- [Measurements](measurements.md): what the hardware does, measured on it
