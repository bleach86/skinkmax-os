# The clock

MiSTer sends its time, in seconds, once as the core loads (`hps_io`'s
`TIMESTAMP`). The clock counts on from it in nanoseconds: 14 ns each cycle of
the 70 MHz clock, plus 2/7 ns carried as a fraction, so it keeps exact time.
A reset from the OSD leaves it running.

Its registers are those of Goldfish's RTC, the clock in Android's emulator,
so Linux's `rtc-goldfish` runs it: reading the time, setting it, and the
alarm with its interrupt. The kernel sets the system's time from it at boot.

| Offset | Register     | Contents                                                     |
| ------ | ------------ | ------------------------------------------------------------ |
| 0x00   | TIME_LOW     | the time's low half; reading it keeps the high half for 0x04 |
| 0x04   | TIME_HIGH    | the high half kept by the last TIME_LOW read                 |
| 0x08   | ALARM_LOW    | the alarm's low half; writing it sets the alarm              |
| 0x0C   | ALARM_HIGH   | the alarm's high half                                        |
| 0x10   | IRQ_ENABLED  | interrupt when the alarm goes off                            |
| 0x14   | CLEAR_ALARM  | cancels the alarm                                            |
| 0x18   | ALARM_STATUS | the alarm is set and hasn't gone off                         |
| 0x1C   | CLEAR_IRQ    | clears the interrupt                                         |

**MiSTer's time is local time, not UTC.** Main_MiSTer sends both its clock
messages in local time: `UIO_RTC` always (from `localtime()`), and
`UIO_TIMESTAMP` shifted by the local offset for every core but three it
names. So the core can't learn UTC or the offset. Skink Max keeps the hardware clock as
local time, as a PC that also runs Windows does: the kernel first sets its
time from the clock as UTC, then dinit-chimera's `hwclock` service sets it
again, reading the clock as local time because `/etc/hwclock` says
`localtime` (base-skinkmax's default). The local time is in the zone
`/etc/localtime` names, the owner's to set in `skinkmax-config`: a link to
one of `/usr/share/zoneinfo`'s (the `tzdb` package, IANA's database). With
none, the clock is taken as UTC.
