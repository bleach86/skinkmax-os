# The CPU

VexiiRiscv, 64-bit: RV64IMAFDC with supervisor mode and the MMU, L1 caches, a
branch target buffer, a return-address stack and GShare branch prediction, with
result forwarding on, and Zicbom, the cache-block instructions. The options
measured below were:

```
--xlen=64 --with-rvm --with-rva --with-rvf --with-rvd --with-rvc
--with-supervisor --with-fetch-l1 --with-lsu-l1
--with-btb --with-ras --with-gshare --regfile-async --allow-bypass-from=0
```

The core as built adds 32 KB caches of 8 ways (see [Caches](memory.md#caches)),
64-bit memory buses to match the DDR3 port, the cycle and instret counters,
`--with-rvZcbm`, and the address map as its memory regions: RAM cached and
executable, everything else uncached. `rtl/vexii/generate.sh` in the core's
repository makes it, from VexiiRiscv commit 0896e24a.

VexiiRiscv ships with forwarding off. Without `--allow-bypass-from=0`, an
instruction that needs the previous one's result waits for it to be written
back, and CoreMark drops from 3.06 to 2.10 per MHz.

## How it was chosen

Each core was built in Quartus 24.1 Lite for the DE10-Nano's FPGA
(5CSEBA6U23I7) with its ports as virtual pins, and run through CoreMark in
simulation:

- **CoreMark/MHz** is NaxSoftware's CoreMark port, the prebuilt rv32ima or
  rv64imafdc binary, 10 iterations, with memory that never stalls. VexiiRiscv
  ran in its own test bench. VexRiscv ran in a Verilator harness of ours. Every
  run passed CoreMark's own validation.
- **Fmax** is Quartus's worse result of its two slow corners (100 °C and
  −40 °C).
- **CoreMark** is CoreMark/MHz × Fmax.

| Core                                       | CoreMark/MHz | Fmax          | CoreMark  | ALMs   | RAM blocks | DSP |
| ------------------------------------------ | ------------ | ------------- | --------- | ------ | ---------- | --- |
| VexRiscv, LiteX's Linux build (RV32IMA)    | 2.63         | 120.45 MHz    | ≈ 317     | 1,874  | 12         | 4   |
| VexiiRiscv 32-bit, forwarding on (RV32IMA) | 3.01         | 83.58 MHz     | ≈ 252     | 5,518  | 27         | 4   |
| **VexiiRiscv 64-bit, forwarding on**       | **3.06**     | **74.85 MHz** | **≈ 229** | 12,412 | 44         | 16  |
| VexiiRiscv 64-bit + all `--relaxed-*`      | 2.91         | 70.34 MHz     | ≈ 205     | 12,736 | 44         | 16  |

VexRiscv is the fastest at integer work only because it does the least: no
floating point, 32-bit, small caches. Add those and it would lose most of its
clock advantage. The 64-bit VexiiRiscv was chosen for:

- **Floating point in hardware.** CoreMark is integer-only and doesn't show it.
  On the other cores, every float operation is emulated in software.
- **Rust, ready-made.** `riscv64gc-unknown-linux-musl` is a standard rustup
  target with its standard library prebuilt. RISC-V 32-bit Linux is only a
  Tier 3 Rust target.
- **Room to spare.** 30% of the FPGA leaves plenty for video, sound and the
  rest.

The relaxed options made it slower on both counts, so they stay off.

Ruled out earlier:

- **ao486:** Linux is dropping the 486.
- **TG68K:** no MMU.
- **CVA5:** Quartus Lite can't build its SystemVerilog, even after sv2v.
- **LiteX and linux-on-litex-vexriscv:** a generator with no Verilog of our
  own to work on, and a simulation too slow to boot Linux.
