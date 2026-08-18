# Single-Cycle RISC-V CPU

A single-cycle RV32I processor core implemented in Verilog, featuring a
Register File, ALU, and Control Logic Block. Capable of executing a basic
assembly instruction set including Load, Store, R-type, I-type, and Branch
instructions. Simulated and validated using a self-checking testbench that
assembles and runs a small test program covering every supported
instruction class.

## Features

- **Register File** — 32 x 32-bit general-purpose registers, x0 hardwired to zero
- **ALU** — add, sub, and, or, xor, shifts, signed/unsigned comparisons
- **Control Logic Block** — main opcode decoder + ALU operation decoder
- **Byte-addressable data memory** — supports byte/halfword/word loads and stores
- **Self-checking testbench** — verifies register results after running a hand-assembled test program, including confirming that taken branches actually skip instructions

## Supported instructions

| Class    | Instructions |
|----------|--------------|
| R-type   | `add`, `sub`, `and`, `or`, `xor`, `sll`, `srl`, `sra`, `slt`, `sltu` |
| I-type   | `addi`, `andi`, `ori`, `xori`, `slti`, `sltiu`, `slli`, `srli`, `srai` |
| Load     | `lb`, `lh`, `lw`, `lbu`, `lhu` |
| Store    | `sb`, `sh`, `sw` |
| Branch   | `beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu` |

## How to run

Requires [Icarus Verilog](http://iverilog.icarus.com/).

```bash
cd riscv_cpu
make
```

This assembles the test program and runs the simulation, ending with:

---- Register check ----
PASS: x1 addi (x1) = 5
...
ALL TESTS PASSED
