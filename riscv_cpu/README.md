# Single-Cycle RISC-V CPU

A single-cycle RV32I core written in Verilog, with a register file, ALU,
control logic block, byte-addressable data memory, and a self-checking
testbench that assembles and runs a small test program covering every
supported instruction class.

## Supported instructions

| Class    | Instructions |
|----------|--------------|
| R-type   | `add`, `sub`, `and`, `or`, `xor`, `sll`, `srl`, `sra`, `slt`, `sltu` |
| I-type   | `addi`, `andi`, `ori`, `xori`, `slti`, `sltiu`, `slli`, `srli`, `srai` |
| Load     | `lb`, `lh`, `lw`, `lbu`, `lhu` |
| Store    | `sb`, `sh`, `sw` |
| Branch   | `beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu` |

(Jumps/`jal`/`jalr`/`lui`/`auipc` are intentionally out of scope, matching
the original project description.)

## Architecture

```
                     +-------------+
        PC --------->| instr_mem   |----> instr[31:0]
        ^             +-------------+           |
        |                                        |  decode
        |                          +-------------+-------------+
        |                          |             |             |
        |                    +-----v----+  +-----v-----+  +----v----+
        |                    | control  |  |  imm_gen  |  | reg_file|<--- rd, rs1, rs2
        |                    |  _unit   |  +-----+-----+  +----+----+
        |                    +--+---+---+        |             |
        |                       |   |            |         rdata1,rdata2
        |                 alu_op|   |branch       |             |
        |                       v   |             v             v
        |                 +-----+---v---+   +-----v-----+  ALU operand A
        |                 | alu_control |   |  ALUSrc   |<-------+
        |                 +------+------+   |    mux    |        |
        |                        |          +-----+-----+        |
        |                        v                |               |
        |                  +-----+----------------v---+           |
        |                  |          ALU             |<----------+
        |                  |  result, zero, lt, ltu   |
        |                  +-----+----------------+---+
        |                        |                |
        |                addr    |         branch_taken (funct3-based)
        |                        v                |
        |                  +-----+------+          |
        |                  | data_mem   |          |
        |                  +-----+------+          |
        |                        |                 |
        |                 mem_to_reg mux            |
        |                        |                 |
        |                        v                 |
        |                   write_data -----> reg_file.write_data
        |                                          |
        +--------------- pc + 4  /  pc + imm <------+
```

Everything (PC, register writeback, data memory write) latches on the
same clock edge, which is what makes this a *single-cycle* design: fetch,
decode, execute, memory access, and writeback for one instruction all
happen within one clock period.

## Directory structure

```
riscv_cpu/
├── rtl/
│   ├── alu.v              -- arithmetic/logic unit
│   ├── alu_control.v      -- decodes funct3/funct7 -> ALU op select
│   ├── control_unit.v     -- decodes opcode -> datapath control signals
│   ├── imm_gen.v          -- sign-extends I/S/B immediates
│   ├── register_file.v    -- 32 x 32-bit registers, x0 hardwired to 0
│   ├── instr_mem.v        -- instruction ROM (loaded via $readmemh)
│   ├── data_mem.v         -- byte-addressable data RAM
│   └── cpu_singlecycle.v  -- top-level datapath wiring it all together
├── tb/
│   └── tb_cpu.v           -- self-checking testbench
├── scripts/
│   └── assemble.py        -- tiny hand-rolled assembler -> program.hex
├── sim/
│   └── program.hex        -- assembled test program (generated)
├── Makefile
└── README.md
```

## How to run

Requires [Icarus Verilog](http://iverilog.icarus.com/) (`iverilog` / `vvp`).

```bash
# from the riscv_cpu/ directory
make            # assembles the test program and runs the simulation
```

Or step by step:

```bash
cd sim
python3 ../scripts/assemble.py     # writes program.hex
iverilog -g2012 -o sim.out \
  ../rtl/alu.v ../rtl/alu_control.v ../rtl/control_unit.v \
  ../rtl/imm_gen.v ../rtl/register_file.v ../rtl/instr_mem.v \
  ../rtl/data_mem.v ../rtl/cpu_singlecycle.v ../tb/tb_cpu.v
vvp sim.out
```

Expected output ends with:

```
---- Register check ----
PASS: x1  addi (x1) = 5
PASS: x2  addi (x2) = 10
...
ALL TESTS PASSED
```

## The test program

`scripts/assemble.py` hand-assembles a small program that exercises every
instruction class and both branch outcomes (taken/not-taken paths are
each checked by confirming the "skipped" instruction never executes):

1. `addi`/`addi` set up two register values
2. `add` combines them (R-type)
3. `sw` writes the result to memory, `lw` reads it back (Store/Load)
4. `beq` branches over a dummy instruction to prove branch-taken works
5. More R-type ops (`sub`, `and`, `or`, `slt`) run on the loaded values
6. `bne` branches over another dummy instruction
7. `sb`/`lb` and `sh`/`lh` exercise byte- and halfword-sized memory access

The testbench (`tb/tb_cpu.v`) runs the core for 25 cycles and checks the
final value of every register that should have been written, including
that the two "skipped" registers (`x5`, `x11`) are still zero — proof the
branches actually redirected the PC rather than just falling through.

## Design notes

- Instruction and data memories are simple behavioral models
  (`$readmemh`/`initial` blocks) intended for simulation, not direct
  ASIC/FPGA synthesis — standard for a coursework/personal-project style
  single-cycle core.
- `alu.v` always computes `zero`/`less_than`/`less_than_u` regardless of
  the selected operation, so the branch comparator can use whichever flag
  a given branch type needs without a second ALU pass.
- `is_rtype` (`opcode[5]`) is threaded into `alu_control.v` because it's
  the one bit that distinguishes R-type `add`/`sub` (which differ by
  `funct7[5]`) from I-type `addi` (whose top immediate bit is *not* a
  `funct7` field and must always mean "add").
