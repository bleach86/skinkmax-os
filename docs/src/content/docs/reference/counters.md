---
title: "Memory counters"
---

Counters on the CPU's port to RAM, for measuring what cache misses cost a
program. They count from when the core loads and never stop or clear: read
them before and after, and take the difference.

Reading CYCLES takes a snapshot of all the others at the same clock, and
0x08–0x40 read that snapshot, so a set read from CYCLES up agrees with
itself.

**Base:** 0x1000_9000. **Interrupt:** none. **Linux:** no driver; map the
page through `/dev/mem` as root.

| Offset | Register       | Counts |
| ------ | -------------- | ------ |
| 0x00 | CYCLES         | clocks, at 70 MHz |
| 0x08 | FETCH_REFILLS  | instruction cache refills |
| 0x10 | FETCH_WAIT     | clocks the instruction cache waited for a refill |
| 0x18 | DATA_REFILLS   | data cache refills |
| 0x20 | DATA_WAIT      | clocks the data cache waited for a refill |
| 0x28 | WRITEBACKS     | data cache write-backs |
| 0x30 | WRITEBACK_WAIT | clocks a write-back waited or ran |
| 0x38 | REFILL_WAIT    | clocks either cache waited for a refill |
| 0x40 | BUSY           | clocks the RAM port was doing anything |

All are 64-bit and read-only. A write, or an offset from 0x48 in each 0x80
bytes, faults.
