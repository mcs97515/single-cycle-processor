# CP3 — Prefetch, Branch Prediction, Execute

Runs the CP3 simple loop program to HALT with R2 = 2, writes R2 to `R2DATA` in the memory model, and self-checks the result. Unconditional branches are predicted in IF and cost zero cycles. The full writeup is in the CP3 report.

## Run the demo

From this folder:

```
make asm ASM=testbenches/cp3_loop.asm   # assemble -> testbenches/cp3_loop.mem + .lst
make run TB=cp3_loop_tb                 # run to HALT, self-check, open GTKWave
```

GTKWave opens with the demo signals already loaded (`testbenches/cp3_loop_tb.gtkw`), including `instr_ascii` as ASCII mnemonics. `make run TB=cp3_load_tb` does the same for the LOAD test.

Other commands: `make list` (all testbenches), `make sim TB=<name>` (run without GTKWave), `make emu MEM=<name>` (class emulator's expected memory), `make clean`.

## Layout

```
src/
  scc_f26_top.v           top level: scc + memory (structural only)
  scc.v                   SCC core (structural only: instances and wires)
  Instruction_and_Data.v  64 KB byte-addressed memory; 2 instruction read ports + 1 data port
  IF   program_counter, fetch_enable, branch_predict, steer_branch, steer_pc
  ID   decode, steer_rf_read2, register_file
  EXE  steer_alu_b, alu, flags_register, branch_resolve
  WB   steer_wb, commit_gate, error_flags
  adder.v, mux2.v         primitives
testbenches/
  cp3_loop.asm/.lst/.mem  CP3 loop program (author: Michael See)
  cp3_loop_tb.v           CP3 demo testbench
  cp3_load.asm/.lst/.mem  LOAD / clk_en test program
  *_tb.v                  one unit testbench per module, plus integration benches
```

The class assembler and emulator are in `../Assembler/` and `../Emulator/`.

## Branch prediction

IF reads the instruction at PC and prefetches the word at PC+4 on the second instruction port.
- **Look-ahead:** if the word at PC+4 is an unconditional `B`, the next PC is its target. The `B` is never fetched or executed.
- **Fallback:** a `B` landed on directly is predicted from the current word.
- **Priority:** a taken `B.cond` in the current slot has priority over the look-ahead.
- **Conditional branches** are resolved in EXE from the NZCV flags.

Flags match the class emulator, including SUB's carry, which is a borrow (C = 1 when a < b), unlike ARM.

## Status

All 17 testbenches pass (`cp3_loop_tb` 20/20). Each was also checked by deliberately breaking the RTL and confirming it fails.

**Not yet implemented (CP4):**
- MOVT, CLR, SET, LSL/LSR, MOVF/SAVF, register MOV, PUSH/POP and BR
- the upper half of MUL into R12
- the microcode test
- bubble sort

**CP5:**
- HALT memory dump for the SelfChecker

See `../2_IF_and_ID/README.md` for Makefile and Windows setup notes.
