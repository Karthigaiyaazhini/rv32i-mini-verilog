# Mini Single-Cycle RV32I Core (Verilog)

A clean, modular, synthesizable single-cycle **RV32I RISC-V** processor core implemented in Verilog HDL, verified with Verilator lint checks and a self-checking testbench executing arithmetic, load/store, and conditional branch instructions.

## Supported Instructions
- **R-type:** `ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLL`, `SRL`, `SRA`, `SLT`
- **I-type ALU:** `ADDI`, `ANDI`, `ORI`, `XORI`, `SLTI`
- **Memory:** `LW`, `SW`
- **Branch / Jump / Upper:** `BEQ`, `BNE`, `JAL`, `LUI`

## Architecture
- **`rtl/rv32i_alu.v`:** 32-bit ALU with `zero` flag.
- **`rtl/rv32i_regfile.v`:** 32x32 register file with `x0` hardwired to `0`.
- **`rtl/rv32i_immgen.v`:** Sign-extended immediate generator for I, S, B, U, and J formats.
- **`rtl/rv32i_control.v`:** Main opcode and ALU control decoder.
- **`rtl/rv32i_top.v`:** Top-level single-cycle datapath with PC logic and memory interfaces.
- **`tb/tb_rv32i_top.v`:** Self-checking testbench running an RV32I program (`addi`, `add`, `sw`, `lw`, taken `beq`, `sub`).

## How to Run
    verilator --lint-only -Wall --top-module rv32i_top rtl/rv32i_top.v rtl/rv32i_control.v rtl/rv32i_immgen.v rtl/rv32i_regfile.v rtl/rv32i_alu.v
    iverilog -o rv32i.vvp rtl/rv32i_alu.v rtl/rv32i_regfile.v rtl/rv32i_immgen.v rtl/rv32i_control.v rtl/rv32i_top.v tb/tb_rv32i_top.v
    vvp rv32i.vvp
    gtkwave rv32i_top.vcd &

## Simulation Waveform
RV32I single-cycle instruction execution showing PC progression, ALU results, register writeback, and memory access.

![RV32I Mini GTKWave Waveform](docs/rv32i_mini_waveform.png)
