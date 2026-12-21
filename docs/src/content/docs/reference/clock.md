---
title: "The clock"
---

A real-time clock counting nanoseconds since 1970, with an alarm. It has
the registers of Goldfish's RTC, the clock in Android's emulator.

The MiSTer sets it when the core loads, from its own clock in **local
time**, not UTC: the MiSTer gives the core no way to learn UTC. After
that it counts on by itself; a reset leaves the time as it is. If the
MiSTer had no time yet, neither does the clock: Linux sets its own from the
network, with chrony.

**Base:** 0x1000_3000. **Interrupt:** PLIC source 3, the alarm.
**Linux:** `rtc-goldfish` (`google,goldfish-rtc`). Skink Max's
`/etc/hwclock` says `localtime`, so Linux reads it as local time in the
zone `/etc/localtime` names.

| Offset | Register     | Contents |
| ------ | ------------ | -------- |
| 0x00 | TIME_LOW     | read: the time's low 32 bits, keeping the high 32 for TIME_HIGH; a 64-bit read gives the whole time. Write: sets the low 32 bits |
| 0x04 | TIME_HIGH    | read: the high 32 bits kept by the last TIME_LOW read. Write: sets the high 32 bits |
| 0x08 | ALARM_LOW    | write: sets the alarm, this low half with the high half last written to ALARM_HIGH (or bits 63–32 of a 64-bit store). Read: the alarm |
| 0x0C | ALARM_HIGH   | write: the alarm's high half, for the next ALARM_LOW write |
| 0x10 | IRQ_ENABLED  | bit 0: interrupt when the alarm goes off |
| 0x14 | CLEAR_ALARM  | write: cancels the alarm |
| 0x18 | ALARM_STATUS | bit 0: the alarm is set and hasn't gone off |
| 0x1C | CLEAR_IRQ    | write: clears the interrupt |

The registers repeat every 0x20 through the page. A reset cancels the
alarm, clears the interrupt and IRQ_ENABLED.
