# Problems found running other groups' testcases (CP5)

Each entry lists the group, the test, what went wrong, how we got past it, and whether it has been reported to that group. Tests come from the class repo, `Class-ISA-2026-Working/F26_Testcases/`.

## Summary

| Group | Test | Result on our SCC | Problems |
|---|---|---|---|
| 2 | bit_packed_physics_updater | PASS with their testbench, unchanged (10/10 results, HALT reached) | none |
| 4 | array_stats_mul | PASS using our program runner and the SelfChecker (sum 40, min 1, max 9, evens 4, checksum 0xAC, 554 cycles). Updated testbench (2026-10-22) times out on our SCC until err_f reports HALT | 1 (fixed), 2, 3 |
| 4 | bubble_sort | PASS using our program runner and the SelfChecker (500 cycles). Updated testbench (2026-10-22) times out on our SCC until err_f reports HALT | 1 (fixed), 2, 3 |

## Self-check (forced fail), for the CP5 handout

Each test was run on our SCC with its own testbench, unchanged, after changing one input value in a copy of its `.asm` (2026-10-22). Every testbench reported FAIL, so all three self-check.

| Group | Test | Runs to completion | Forced fail | What the testbench reported |
|---|---|---|---|---|
| 2 | bit_packed_physics_updater | Yes (10/10 entities) | entity 0 word 0x0300E032 changed to 0x0300E033 | entity 0 mismatch, TEST FAILED |
| 4 | bubble_sort | Yes (11 checks, 500 cycles) | first element 5 changed to 99 | Array[7], [8], [9] wrong, TEST FAILED |
| 4 | array_stats_mul | Yes (6 checks, 554 cycles) | first element 9 changed to 11 | sum, max and checksum wrong, TEST FAILED |

## Issues

### 1. Group 4 testbenches only compile on Group 4's SCC

- **Tests:** `tb_array_stats_mul.v`, `tb_bubble_sort.v`
- **Found:** 2026-10-20
- **What happens:** both testbenches read signals inside Group 4's own design, so they fail to compile on any other group's SCC ("Unable to bind wire/reg/memory"). The paths they use:
  - `DUT.memory.memory` (memory array, 8 uses)
  - `DUT.scc.REGS.registers` (register file, 2 uses)
  - `DUT.scc.pc_v` (5 uses)
  - `DUT.scc.ucode_reg_write_addr_v`, `DUT.scc.ucode_reg_write_en`, `DUT.scc.ucode_stall`
  - `DUT.scc.data_mem_wr_request`
- **Workaround:** ran their `.asm` programs on our SCC with `make prog ASM=<path>`. It uses `run_program_tb`, which only touches the top-level ports, then compares the `scc_out.txt` memory dump with the class emulator using the class SelfChecker. Both programs pass, and the array_stats_mul results match their README.
- **Fix needed from Group 4:** check results through `scc_out.txt` (as Group 2 does) or through top-level ports only.
- **Reported to Group 4:** not yet
- **Status:** fixed. The testbenches updated in the class repo on 2026-10-22 (d4f047c, a2f513d) read `scc_out.txt` and use only top-level ports. They compile on our SCC unchanged.

### 2. Group 4 data is outside the class emulator's memory

- **Tests:** `array_stats_mul.asm` (data at 0xD600), `bubble_sort.asm` (data at 0xD500)
- **Found:** 2026-10-20
- **What happens:** the class emulator's `src/config.json` sets `"memory": 16384` (16 KB). Loading either program makes the emulator panic with "index out of bounds: the len is 16384 but the index is 54784", so it gives no expected results to check against.
- **Workaround:** `make prog` runs the emulator with a copy of `config.json` set to 65536 (generated in `testbenches/emu64/`). Neither the class emulator nor our copy of it is edited. With that, the SelfChecker passes both programs over the full 64 KB.
- **Fix needed:** Group 4 moves its data below 0x4000, or the class emulator's memory is raised to 64 KB (Dr. Herring's call).
- **Reported to Group 4:** not yet
- **Status:** still open on 2026-10-22. The updated `array_stats_mul.asm` (b0ed6a3) still puts its results at 0xD640.

### 3. Updated Group 4 testbenches time out on our SCC (our bug)

- **Tests:** `tb_array_stats_mul.v`, `tb_bubble_sort.v` (versions of 2026-10-22)
- **Found:** 2026-10-22
- **What happens:** both testbenches wait for `err_f` to read 2'b01 (normal HALT) or 2'b10 (error), as the ISA's error indication section defines. Our `error_flags` drives a constant 2'b00, so `err_f` never changes, and both report "timeout" at 100 us. Our own testbenches watch `halt_f` instead, which is why this was not caught.
- **Workaround:** none needed in their tests. With `err_f` set to 2'b01 on HALT in a scratch copy of our source, both pass on our SCC: bubble sort 11 checks with 0 errors (500 cycles), array stats 6 checks with 0 errors (554 cycles). Their test also needs `mul_microcode.mem` in the run folder, since our microcode ROM loads it from there.
- **Fix needed:** ours. `err_f` must be 2'b01 on HALT (and 2'b10 for divide by zero once DIV is added).
- **Reported to Group 4:** not needed
- **Status:** fixed in our SCC on 2026-10-22. `error_flags` now drives 2'b01 while `halt_f` is high, and both tests pass unchanged.

## Coverage sheet notes

- The Data Register "MUL" cell shows `1900-01-04`. Excel turned "1, 4" into a date.
