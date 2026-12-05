# CP5: Running Testcases

Runs our testcase (the box calculator) and the other groups' testcases from the class test bank, and brings the SCC up to ISA F2026.3:
- MUL/MULS are signed, with the signed high word in R12.
- DIV/DIVS run as microcode.
- PUSH/POP use a 16-word stack through R13, with the S (stack full) flag.
- Divide by zero stops the core with err_f = 2'b10.
- CMP/SUBS set C as the carry out.
- HALT drives err_f = 2'b01.

## Run

From this folder:

```
make ucode                                         # assemble the microcode -> testbenches/mul_microcode.mem
make asm ASM=group3_testcase/box_calc.asm          # our CP5 testcase (self-checking)
make run TB=box_calc_tb
make asm ASM=testbenches/cp5_div.asm               # DIV/DIVS: 26 cases
make run TB=cp5_div_tb
make asm ASM=testbenches/cp5_div0.asm              # divide by zero, register and immediate forms
make asm ASM=testbenches/cp5_div0_imm.asm
make run TB=cp5_div0_tb
make asm ASM=testbenches/cp5_stack.asm             # PUSH/POP and the S flag
make run TB=cp5_stack_tb
make prog ASM=path/to/prog.asm                     # any program: SCC vs class emulator, SelfChecker
```

The CP4 programs still run the same way (`bubble_sort`, `max_find`, `cp4_mul`, `br_test`). Run `make ucode` first after a fresh checkout, because every test that runs a program needs the ROM image.

`make prog` assembles the program, runs it on the SCC with `run_program_tb` (top-level ports only), and writes the memory dump `scc_out.txt` at HALT. It then runs the class emulator with 64 KB of memory and compares the two with the class SelfChecker. Outputs go to `testbenches/progs/`. The emulator's headless mode is slow (box_calc takes a few minutes).

Other groups' testcases are in the class repo, `Class-ISA-2026-Working/F26_Testcases/`. Assemble the `.asm` to `output.mem`, copy `testbenches/mul_microcode.mem` next to it, and compile their testbench with `src/*.v`. Results and every problem found are in `GROUP_TEST_ISSUES.md`.

## Layout

```
src/
  scc_f26_top.v, scc.v    structural only (instances and wires)
  microcode_rom.v         microcode ROM, instantiated in scc.v
  Instruction_and_Data.v  memory: 2 instruction read ports + 1 data port, dumps scc_out.txt on HALT
  IF   program_counter, fetch_enable, branch_predict, steer_branch, steer_pc
  ID   microcode_handler, steer_inst, decode, steer_rf_read2
  REGS register_file, flags_register, steer_rf_ports
  EXE  steer_alu_b, alu, shifter, branch_resolve
  MEM  commit_gate, stack_unit
  WB   steer_wb, error_flags
  adder.v, mux2.v         primitives
microcode/
  mul_microcode.asm       the multiply and divide microcode (class ISA assembly)
group3_testcase/
  box_calc.asm, box_calc_tb.v, README.md   our testcase, as submitted to the class test bank
testbenches/
  cp5_div.asm             26 DIV/DIVS cases
  cp5_div0.asm, cp5_div0_imm.asm   divide by zero
  cp5_stack.asm           PUSH and POP
  run_program_tb.v        runs any program through the top-level ports (used by make prog)
  *_tb.v                  one testbench per module, plus program-level testbenches
```

## How the microcode works

- **Entry.** When the program's current instruction is MUL, MULS, DIV or DIVS, `microcode_handler` (ID stage) freezes the PC. It copies the operands into a **scratchpad register bank** (scratchpad R0 = Rs, scratchpad R1 = Rt or the sign-extended immediate), then starts the micro-PC at that instruction's vector: 0x00 MUL reg, 0x04 MUL imm, 0x08 MULS reg, 0x0C MULS imm, 0x10 DIV reg, 0x14 DIV imm, 0x18 DIVS reg, 0x1C DIVS imm.
- **Run.** ID decodes microcode ROM words in place of program words, and they execute on the normal datapath. Microcode registers and flags are a separate scratchpad set, so a routine can't clobber the program's registers or NZCV.
- **Multiply.** Unsigned shift-and-add gives a 64-bit product. The high word is then corrected to the signed product: high - (A < 0 ? B : 0) - (B < 0 ? A : 0). MULS sets N = low[31], Z = (low == 0), C = (signed high != 0) and V = the signed product doesn't fit in 32 bits, the same as the class emulator.
- **Divide.** Takes |A| and |B| and runs 32 restoring steps. Each step shifts the next bit of |A| into the remainder, and subtracts |B| when the remainder is at least |B| (an unsigned compare, so it relies on C being the carry out). The remainder then takes the sign of A, and the quotient is negated when the signs differ, so the quotient truncates toward zero. 0x80000000 / -1 gives 0x80000000 with remainder 0 without a special case. DIVS sets N and Z from the quotient, clears C, and sets V when the operands have the same sign but the quotient is negative, which only happens on that overflow.
- **Return.** Each routine ends with a `HALT`, which the handler treats as a micro-return, not a real halt. On that cycle it writes scratchpad R2 (low word or quotient) to Rd and scratchpad R3 (high word or remainder) to R12, releases the PC, and returns to idle. Plain MUL and DIV leave the flags unchanged. MULS and DIVS publish theirs with `SAVF`.
- **Divide by zero.** The handler checks the divisor (the ALU's B operand) before the routine starts. When it is 0, the routine never starts, the PC stays on the DIV, and the register and flag writes are blocked. On that clock edge `div_error` is set and held until reset, and `error_flags` reports err_f = 2'b10. err_f comes from that register, so it never pulses while operands settle.

## How PUSH and POP work

- **The stack** is 16 words at the top of the 64 KB memory, from 0xFFC0 (empty) up to 0x10000 (full). R13 resets to 0xFFC0. This is where the class emulator puts it when it runs with 64 KB, since it places the stack at memory size - 64. With its default 16 KB config the emulator's stack is at 0x3FC0 instead, so a program that reads R13 or the stack words directly only matches ours when the emulator runs with 64 KB. `make prog` already uses 64 KB.
- **One cycle each.** Decode makes PUSH and POP read R13 on read port 1, and PUSH reads Rd on read port 2 (the data to store). `stack_unit` (MEM stage) gives the memory address and the new R13. The new R13 goes through register write port 2, so POP writes Rd and R13 on the same edge.
- **PUSH Rd**: stores Rd at [R13] and adds 4 to R13. The PUSH that fills the stack sets S. A PUSH while full overwrites the top word (0xFFFC) and leaves R13 and S alone.
- **POP Rd**: subtracts 4 from R13, loads [R13] into Rd and clears S. On an empty stack Rd gets 0 and R13 stays. For POP R13 the popped value wins, as in the emulator.
- **S** is bit 4 of MOVF and SAVF. Only PUSH, POP and a program SAVF change it. The SAVF at the end of the MULS and DIVS microcode leaves it alone.

## Status

All 27 testbenches pass. Highlights:
- `box_calc_tb` 37/37: all 35 result words match, and the program's own self-check reports 0x600D.
- `cp5_div_tb` 116/116: 26 DIV/DIVS cases (every sign combination, immediates, overflow, flags, Rd aliasing, R12 as a source, DIV followed by B) match the ISA rules. No register is clobbered across any divide, and plain DIV leaves NZCV unchanged. The same program matches the updated class emulator over all of memory.
- `cp5_div0_tb` 40/40: DIV by a zero register and DIVS by #0 both stop with err_f = 2'b10, never start the microcode, and write nothing. They are still stopped 200 cycles later.
- `cp5_stack_tb` 52/52: R13 at reset, last in first out, POP on an empty stack, S set by exactly the 16th PUSH, PUSH while full, popping back to empty, S through SAVF/MOVF (and kept by MULS and DIVS), PUSH and POP leaving NZCV alone, and PUSH R13 / POP R13. R13 never changes except on a PUSH or POP. The same program matches the class emulator over all of memory, including the stack words.
- `cp4_mul_tb` 126/126: all 28 multiply cases match the updated class emulator (signed high word) over all of memory.
- `microcode_handler_tb` 127/127 and `microcode_rom_tb` 20/20: sequencing, all 8 vectors, divide-by-zero handling, and the ROM's contents.

Other groups' testcases, run with their own testbenches unchanged: Group 2 `bit_packed_physics_updater` and Group 4 `bubble_sort` and `array_stats_mul` all pass. Each one also reports FAIL when an input value is changed, so all three self-check. Details are in `GROUP_TEST_ISSUES.md`.

**Not yet done:**
- the CP5 writeup

See `../2_IF_and_ID/README.md` for Makefile and Windows setup notes.
