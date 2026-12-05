# 32-bit Single-Cycle Processor (SCC)

A 32-bit single-cycle processor written in Verilog for the class's own ARM-inspired instruction set, built over five checkpoints in **CSEE 4290 Computer Architecture** at the University of Georgia (Fall 2026). Team members: Michael See, Aidan Carr, Kai DeVito, and Uchechukwu Onwukeme.

The final core runs real programs (bubble sort, array statistics, and other groups' testcases from the class test bank), and every program is checked against the class emulator word for word.

## Highlights

- **Six-stage datapath** in one cycle: IF, ID, register read, EXE, MEM, WB.
- **Branch prediction in fetch.** IF prefetches the word at PC+4, so unconditional branches are predicted ahead of time and cost zero cycles. Conditional branches resolve in EXE from the NZCV flags.
- **Multiply and divide in microcode.** MUL, MULS, DIV and DIVS run as routines written in the class ISA, assembled by the class assembler, and loaded into a separate microcode ROM. They execute on the normal datapath using a scratchpad register bank and scratchpad flags, so a routine can't clobber the program's registers.
  - Multiply: shift-and-add to a 64-bit product, with the signed high word in R12.
  - Divide: 32-step restoring division, truncating toward zero, with the remainder in R12.
  - Divide by zero stops the core with an error code before the routine starts.
- **Hardware stack.** PUSH and POP use a 16-word stack through R13 with a stack-full flag, one cycle each.
- **Verification.** One testbench per module plus program-level testbenches (27 in the final checkpoint, all passing). `make prog` runs any program on the processor and on the class emulator, then compares the full memory dumps with the class SelfChecker.

## Repository layout

```
SCC/
  1_Top_Level/                 CP1: top-level ports and skeleton
  2_IF_and_ID/                 CP2: fetch and decode (also has Makefile and Windows setup notes)
  3_Prefetch_BranchPred_Exe3/  CP3: prefetch, branch prediction, execute
  4_Execute_Complete/          CP4: full execute, multiply microcode
  5_Running_Testcases/         CP5: divide microcode, PUSH/POP, class test bank  <- final version
  CONVENTIONS.md               team coding conventions
isa-tools/                     class ISA tooling (see below)
cache-simulator/               cache simulator in C, plus a Verilog LRU module
```

Each checkpoint folder has its own README with run instructions, its source layout, and test results. **Start with `SCC/5_Running_Testcases/`**, which is the finished processor.

## Running it

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/), GNU Make, and Python 3 (for the assembler). GTKWave is optional for waveforms.

```
cd SCC/5_Running_Testcases
make ucode                                  # assemble the microcode ROM (run this first)
make asm ASM=group3_testcase/box_calc.asm   # our class test bank program
make run TB=box_calc_tb
make prog ASM=path/to/program.asm           # any program: processor vs. class emulator
```

## The class ISA tooling (`isa-tools/`)

The instruction set, assembler (Python), emulator (Rust), memory module and SelfChecker are shared class projects that each year's class extends. This folder is the Fall 2026 version.

This year, I was one of two students who volunteered to maintain the tooling. I took the ISA changes the class agreed on, implemented them in the assembler and emulator, and verified them on our processor:
- PUSH and POP, and the stack base
- signed divide (DIV/DIVS)
- 64-bit multiply with the high word in R12
- a carry-flag fix
- a test bank for the new instructions

The rest of the tooling is the work of past and present CSEE 4290 students and the course staff.

## Credits

- Team: Michael See, Aidan Carr, Kai DeVito, Uchechukwu Onwukeme
- CSEE 4290 Computer Architecture, University of Georgia, Fall 2026
- Course taught by Dr. Chris Herring
- Class ISA tooling: CSEE 4290 students, past and present
