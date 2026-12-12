# Memory counters

Counters on the DDR3 port, to measure what the caches' misses cost. They
count from power-up and never stop or clear; software reads them before and
after and takes the differences. Reading CYCLES takes all the others at the
same clock, so a set read from CYCLES up agrees with itself.

| Offset | Register       | Counts                                     |
| ------ | -------------- | ------------------------------------------ |
| 0x00   | CYCLES         | clocks                                     |
| 0x08   | FETCH_REFILLS  | instruction-cache refills                  |
| 0x10   | FETCH_WAIT     | clocks the instruction cache waited on one |
| 0x18   | DATA_REFILLS   | data-cache refills                         |
| 0x20   | DATA_WAIT      | clocks the data cache waited on one        |
| 0x28   | WRITEBACKS     | data-cache write-backs                     |
| 0x30   | WRITEBACK_WAIT | clocks a write-back waited or ran          |
| 0x38   | REFILL_WAIT    | clocks either cache waited on a refill     |
| 0x40   | BUSY           | clocks the DDR3 port was doing anything    |
