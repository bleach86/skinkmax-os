# Random numbers

The noise is ring oscillators, one bit a clock. The two health tests of
NIST SP 800-90B (4.4.1 and 4.4.2) run on every sample, and over the first
1,024 before any output, with cutoffs worked out for the noise's measured
entropy. The samples are folded into 64-bit words in a queue of 512, a word
every 14.6 µs. A failed test empties the queue and stops the words until
software starts the tests again. A raw mode gives the noise unfolded, for
measuring it.

| Offset | Register | Contents                                                                         |
| ------ | -------- | -------------------------------------------------------------------------------- |
| 0x00   | DATA     | the next word, taken by the read; 0 when the queue is empty                      |
| 0x08   | STATUS   | words queued; a test has failed, and which; the start-up tests are running; raw  |
| 0x10   | CONTROL  | raw; any write empties the queue, clears a failure and starts the start-up tests |

Linux's driver, `skinkmax_rng`, is a `hw_random` source: the kernel seeds
its own generator from it and keeps mixing it in, and programs get the
kernel's generator. `/dev/hwrng` reads it directly.
