---
title: "Random numbers"
---

A hardware random number generator. Its noise source is ring oscillators,
one bit a clock. NIST SP 800-90B's two continuous health tests run on
every bit (the repetition count test, cutoff 63, and the adaptive
proportion test, cutoff 759 in each window of 1,024), and on the first
1,024 bits before any output. Each output word folds 1,024 bits into 64,
into a queue of 512 words.

A failed test empties the queue and stops output until software restarts
the tests by writing CONTROL. Raw mode gives the noise unfolded, for
measuring it.

**Base:** 0x1000_7000. **Interrupt:** none. **Linux:** `skinkmax_rng`, a
`hw_random` source (`skinkmax,rng`). The kernel seeds and keeps mixing its
own generator from it; `/dev/hwrng` reads it directly.

| Offset | Register | Contents |
| ------ | -------- | -------- |
| 0x00 | DATA    | the next word, taken by the read; 0 when the queue is empty |
| 0x08 | STATUS  | bits 9–0: words queued. Bit 16: a test failed, no output. Bit 17: the repetition count test failed. Bit 18: the adaptive proportion test failed. Bit 19: the start-up tests are running. Bit 20: raw mode |
| 0x10 | CONTROL | bit 0: raw mode. Any write empties the queue, clears a failure and starts the start-up tests again |

All registers are 64-bit, and repeat every 0x20 through the page. Check
STATUS for words queued before reading DATA: a 0 from DATA can also be a
real value.
