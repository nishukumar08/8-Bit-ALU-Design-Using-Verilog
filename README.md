# 8-Bit ALU Design Using Verilog

Design and implementation of an 8-bit Arithmetic Logic Unit using gate-level Verilog.

## Source files
- `gates.v` — basic gates and multiplexers
- `adder.v` — carry-lookahead adder/subtractor
- `units.v` — logic, shifter, and multiplier units
- `alu_top.v` — top-level ALU
- `tb_alu.v` — self-checking testbench

## Simulation and Verification

Simulation Tool: Icarus Verilog

- Total test vectors: 786,432
- Simulation errors: 0
- Verification status: PASS

### Simulation Commands

```bash
iverilog -g2012 -o alu_sim gates.v adder.v units.v alu_top.v tb_alu.v
vvp alu_sim

## Author
Nishu Kumar
