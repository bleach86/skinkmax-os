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
`--with-rvZcbm`, the address map as its memory regions (RAM cached and
executable, everything else uncached), and the extensions below.
`rtl/vexii/generate.sh` in the core's repository makes it, from VexiiRiscv
commit 0896e24a with one option of ours added (`relaxed-bitmanip.patch`).

VexiiRiscv ships with forwarding off. Without `--allow-bypass-from=0`, an
instruction that needs the previous one's result waits for it to be written
back, and CoreMark drops from 3.06 to 2.10 per MHz.

## Extensions

On top of RV64IMAFDC and Zicbom:

- **Sstc**, the supervisor's own timer compare (`stimecmp`). Linux sets its
  next timer interrupt itself, without a call into OpenSBI, so an idle
  kernel sleeps until it's needed (`NO_HZ_IDLE`).
- **A radix-4 divider**, two bits a cycle (`--div-radix=4`). Measured on the
  board, loop included: a 64-bit divide went from 74.2 to 38.6 cycles, a
  32-bit one from 40 to 22.4. A multiply takes 5.1.
- **Zbb, Zbc and Zbkb**, the bit-manipulation instructions, and **Zkne and
  Zknd**, the AES rounds (Zbc brings Zbkc with it). OpenSSL finds them at
  run time and uses them for AES-GCM and SHA-2. Linux uses Zbc for CRC32
  and Zbb for its string functions.

`openssl speed -seconds 2 -bytes 16384 -evp`, in thousands of bytes a
second:

| Cipher            | Before   | With the extensions |
| ----------------- | -------- | ------------------- |
| AES-128-GCM       | 663.55k  | 6,109.01k           |
| ChaCha20-Poly1305 | 1441.79k | 1441.79k            |
| SHA-256           | 1116.72k | 1622.02k            |

ChaCha20 uses none of them. Over SSH the cipher makes no difference: the
PPP link carries about 230–270 KB/s either way, and AES saves only a few
points of the board's CPU (see [Measurements](measurements.md#programs)).

The bit-manipulation results come a stage later than VexiiRiscv puts them
(`--relaxed-bitmanip`, our option). In the first stage they lengthened the
forwarding path, and the CPU's clock missed 70 MHz by 0.309 ns. The
extensions took the core from 77% of the FPGA's ALMs to 81%, and the HDMI
scaler's 148.5 MHz paths then missed by 0.145 ns, so the scaler is built
without its adaptive scanline filter (`MISTER_DISABLE_ADAPTIVE`). As
built, every clock meets timing, at 80%.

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

The relaxed options made it slower on both counts, so they stay off,
except our own one for the bit-manipulation results (see below).

Ruled out earlier:

- **ao486:** Linux is dropping the 486.
- **TG68K:** no MMU.
- **CVA5:** Quartus Lite can't build its SystemVerilog, even after sv2v.
- **LiteX and linux-on-litex-vexriscv:** a generator with no Verilog of our
  own to work on, and a simulation too slow to boot Linux.
