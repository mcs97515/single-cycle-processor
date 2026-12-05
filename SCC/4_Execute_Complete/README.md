# CP4: Execute Complete

Runs the class bubble sort, and runs MUL/MULS (register and immediate forms) as **microcode**. The multiply routines are written in the class ISA, assembled by the class assembler, and loaded into a separate microcode ROM.

## Run

From this folder:

```
make ucode                                   # assemble the multiply microcode -> testbenches/mul_microcode.mem
make asm ASM=testbenches/bubble_sort.asm     # CP4 primary testcase
make run TB=bubble_sort_tb
make asm ASM=testbenches/max_find.asm        # Program 2: max, its index, min and sum of an array
make run TB=max_find_tb
make asm ASM=testbenches/cp4_mul.asm         # Program 3: the four multiply instructions
make run TB=cp4_mul_tb
```

Run `make ucode` first after a fresh checkout, because every test that runs a program needs the ROM image. Other commands: `make list`, `make sim TB=<name>` (no GTKWave), `make emu MEM=<name>` (class emulator's expected memory), `make clean`.

## Layout

```
src/
  scc_f26_top.v           top: scc + memory (structural)
  scc.v                   the six stages + microcode ROM (structural)
  if_stage.v              program_counter, fetch_enable, branch_predict, steer_branch, steer_pc
  id_stage.v              steer_inst, decode, microcode_handler, steer_rf_read2
  regs_stage.v            register_file, flags_register, steer_rf_ports
  exe_stage.v             steer_alu_b, alu, shifter, branch_resolve
  mem_stage.v             commit_gate
  wb_stage.v              steer_wb, error_flags
  microcode_rom.v         microcode ROM, its own file, instantiated in scc.v
  Instruction_and_Data.v  memory: 2 instruction read ports + 1 data port
  adder.v, mux2.v         primitives
microcode/
  mul_microcode.asm       the multiply microcode (class ISA assembly)
testbenches/
  bubble_sort.asm         class bubble sort (copied unchanged from Emulator/examples)
  max_find.asm            Program 2: one pass over a signed array -> max, index of max, min, sum
  cp4_mul.asm             Program 3: 28 multiply cases
  *_tb.v                  one testbench per module, plus program-level testbenches
```

`scc.v`, `scc_f26_top.v` and the `*_stage.v` files hold only instances and wires. Combinational logic is in `always @(*)` blocks and registers are in `always @(posedge clk)` blocks. The two `assign`s left are the memory model's reads and the constant `err_f`, and their comments say why.

## How the microcode works

- **Entry.** When the program's current instruction is MUL/MULS, `microcode_handler` (ID stage) freezes the PC. It copies the operands into a **scratchpad register bank** (scratchpad R0 = Rs, scratchpad R1 = Rt or the sign-extended immediate), then starts the micro-PC at that instruction's vector: 0x00 MUL reg, 0x04 MUL imm, 0x08 MULS reg, 0x0C MULS imm.
- **Run.** ID decodes microcode ROM words in place of program words, and they execute on the normal datapath. Microcode registers and flags are a separate scratchpad set (`register_file`, `flags_register`), so a routine can't clobber the program's registers or NZCV.
- **Algorithm** (`microcode/mul_microcode.asm`): unsigned shift-and-add producing a 64-bit product, the same unsigned product the class emulator computes. While the multiplier is not zero: if its low bit is 1, add the 64-bit multiplicand into the product. Then shift the multiplicand left 1 and the multiplier right 1.
- **MULS flags** are computed in microcode, matching the emulator: N = low[31], Z = (low == 0), C = (high ≠ 0), and V = the *signed* product doesn't fit in 32 bits. `SAVF` publishes them to the program's flags. Plain MUL leaves the flags unchanged.
- **How it knows when to stop.** The loop ends when the shifted multiplier reaches 0, so at most 32 times, and immediately for ×0. The routine then hits its `HALT`, which the handler treats as a micro-return, not a real halt. On that cycle it writes the product low word to Rd and the high word to R12, releases the PC, and returns to idle.

## Status

All 22 testbenches pass. Highlights:
- `bubble_sort_tb` 15/15: the array matches the emulator, is in ascending order, and holds the same values.
- `max_find_tb` 12/12: max 99 (index 5), min -31 and sum 210 match the emulator and a recomputation from the array, and the array is unchanged.
- `cp4_mul_tb` 126/126: all 28 cases (including the immediate #0 and #-1) match the emulator word for word, no register is clobbered across any multiply, and plain MUL leaves NZCV unchanged.
- `microcode_handler_tb` 59/59 and `microcode_rom_tb` 11/11: microcode sequencing and the ROM's contents.

The microcode was also checked on the class emulator itself: on 53 operand pairs it gives the same low word, R12 and NZCV as the emulator's native `MULS`.

**Not yet implemented:**
- PUSH, POP and BR (decoded only)

See `../2_IF_and_ID/README.md` for Makefile and Windows setup notes.
