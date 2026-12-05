# CP5 test runs and issues (final CP5 SCC, 10/25/2026)

Every testbench was run with `make sim TB=<name>` (or `make run`), and every program with `make prog ASM=<file>` (our SCC vs. the class emulator, class SelfChecker). SelfChecker = instruction memory, data memory. Forced fail = the testbench was run on a copy of the program with one input changed.

| Testbench | Group | Program | Result | Cycles | SelfChecker | Forced fail |
|---|---|---|---|---|---|---|
| SCC5_sqrt_tb (new, ours) | 1 | SCC5_sqrt.asm (Integer Square Root, CP4) | PASS 33/33 | 20,702 | PASS, PASS | FAIL reported |
| SCC5_temp_tb (new, ours) | 1 | SCC5_temp.asm (Celsius to Fahrenheit, CP5) | PASS 20/20 | 1,196 | PASS, PASS* | FAIL reported |
| SCC5_bit_packed_physics_updater_tb | 2 | SCC5_bit_packed_physics_updater.asm (CP4) | PASS 10/10 | 396 | PASS, PASS | FAIL reported |
| SCC5_sensor_log_analyzer_tb | 2 | SCC5_sensor_log_analyzer.asm (CP5) | PASS 25/25 | 8,965 | PASS, PASS | FAIL reported |
| SCC5_array_stats_mul_tb | 4 | SCC5_array_stats_mul.asm (CP4) | PASS 6/6 | 554 | PASS, PASS (64 KB) | FAIL reported |
| SCC5_receipt_calculator_tb | 4 | SCC5_receipt_calculator.asm (CP5) | PASS 581/581 words | 31,254 | PASS, PASS | FAIL reported |
| tb_bubble_sort (class repo, 10/22) | 4 | Group 4 bubble_sort.asm | PASS 11/11 | 500 | PASS, PASS (64 KB) | FAIL reported |
| box_calc_tb | 3 | box_calc.asm (CP5) | PASS 37/37 | 6,015 | PASS, PASS | - |
| br_test_tb | 3 | br_test.asm | PASS 11/11 | 14 | PASS, PASS | - |
| cp5_div_tb | 3 | cp5_div.asm | PASS 116/116 | 8,582 | PASS, PASS | - |
| cp5_div0_tb | 3 | cp5_div0.asm, cp5_div0_imm.asm | PASS 40/40 | - | - (stops on error) | - |
| cp5_stack_tb | 3 | cp5_stack.asm | PASS 52/52 | 581 | PASS, PASS | - |
| cp4_mul_tb | 3 | cp4_mul.asm | PASS 126/126 | 4,770 | PASS, PASS | - |
| bubble_sort_tb | Class | bubble_sort.asm | PASS 15/15 | 479 | PASS, PASS | - |
| max_find_tb | 3 | max_find.asm (CP4) | PASS 14/14 (top-level ports and scc_out.txt only, 10/25) | 113 | PASS, PASS (16 KB) | FAIL reported |
| cp3_loop_tb | 3 | cp3_loop.asm | PASS 20/20 | 39 | PASS, PASS | - |
| cp3_load_tb | 3 | cp3_load.asm | PASS 21/21 | 6 | PASS, PASS | - |
| cp2_demo_tb | 3 | cp2_demo.mem | PASS 62/62 | - | - | - |
| microcode_handler_tb | 3 | unit test | PASS 127/127 | - | - | - |
| microcode_rom_tb | 3 | unit test | PASS 20/20 | - | - | - |
| branch_predict_tb | 3 | unit test | PASS 16/16 | - | - | - |
| branch_resolve_tb | 3 | unit test | PASS 113/113 | - | - | - |
| alu_tb | 3 | unit test | PASS 15/15 | - | - | - |
| flags_register_tb | 3 | unit test | PASS 27/27 | - | - | - |
| steer_datapath_tb | 3 | unit test | PASS 160/160 | - | - | - |
| steer_branch_tb | 3 | unit test | PASS 18/18 | - | - | - |
| scc_branch_tb | 3 | unit test | PASS 12/12 | - | - | - |
| decode_tb | 3 | unit test | PASS 161/161 | - | - | - |
| memory_tb | 3 | unit test | PASS 13/13 | - | - | - |
| register_file_tb | 3 | unit test | PASS 19/19 | - | - | - |
| scc_if_tb | 3 | unit test | PASS 7/7 | - | - | - |
| steer_pc_tb | 3 | unit test | PASS 5/5 | - | - | - |
| mux2_adder_tb | 3 | unit test | PASS 9/9 | - | - | - |
| scc_f26_top_tb | 3 | CP1 smoke test | runs (no checks) | - | - | - |

\* SCC5_temp writes no memory, so its testbench checks the registers.

Total: 34 testbenches run, 33 self-checking, 0 failures; 15 programs pass the SelfChecker; 8 of 8 forced-fail runs reported FAIL (7 other-group tests and max_find).

## Forced-fail runs

| Group | Test | Input changed | Testbench reported |
|---|---|---|---|
| 1 | Integer Square Root | input 15 → 17 | root 3 expected, got 4; input changed; TEST FAILED |
| 1 | Celsius to Fahrenheit Converter | input 25 C → 30 C | 11 checks wrong, TEST FAILED |
| 2 | bit_packed_physics_updater | entity 0 word 0x0300E032 → 0x0300E033 | entity 0 mismatch, TEST FAILED |
| 2 | Sensor Log Analyzer | first reading 0xD7 → 0xD8 | 5 results wrong, TEST FAILED |
| 4 | array_stats_mul | first element 9 → 11 | sum, max and checksum wrong, TEST FAILED |
| 4 | bubble_sort | first element 5 → 99 | Array[7], [8], [9] wrong, TEST FAILED |
| 4 | Receipt Calculator | receipt 0 price A 2499 → 2500 | 10 of 581 words wrong, RECEIPT TEST FAILED |

## Issues found

| # | Group | Issue | Status / fix |
|---|---|---|---|
| 1 | 4 | First array_stats_mul and bubble_sort testbenches read signals inside Group 4's design, so they only compiled on Group 4's SCC. | Fixed by Group 4 (10/22): top-level ports and scc_out.txt only. |
| 2 | 4 | Group 4 data is at 0xD500-0xD650, above the class emulator's 16 KB memory; the emulator panics. | Open. make prog runs the emulator with 64 KB; report to Group 4. |
| 3 | 3 (us) | err_f stayed 00 at HALT, so Group 4's testbenches timed out on our SCC. | Fixed in our SCC (10/22): err_f = 01 on HALT. |
| 4 | 1 | Group 1 provided one general top-level testbench, not one per program. | We wrote SCC5_sqrt_tb.v and SCC5_temp_tb.v (10/25). |
| 5 | 1 | SCC5_sqrt.asm comment says the class emulator sets carry backwards after CMP; the emulator now follows F2026.3 and matches. | Report to Group 1 (comment only; results correct). |
| 6 | 1 | SCC5_temp.asm: OR R1, R1, #0x8000 sign-extends to 0xFFFF8000, so it sets bits 31-15, not only bit 15 (R1 = 0xFFFF9E14, N = 1). The program writes no memory, so the SelfChecker data compare is empty; our testbench checks registers. | Matches the ISA and the emulator (not an SCC bug). Report to Group 1. |
| 7 | 2, 4 (our copies) | The bit_packed and array_stats testbenches loaded a .mem name that `make asm` did not write, so make run used a missing file. | Fixed (10/25): each testbench's SCC_MEM_FILE names the .mem that `make asm` writes (SCC5_<name>.asm → SCC5_<name>.mem). |
| 8 | 2 | Sensor Log Analyzer testbench: module name (sensor_log_analyzer_tb) differs from the file name, so make sim -s fails, and it loads output.mem. | Fixed in our copy (10/25): module renamed, SCC_MEM_FILE added. Report to Group 2. |
| 9 | 4 | Receipt Calculator testbench crashes Icarus Verilog 12 (assertion in string_ex_select) when it indexes SystemVerilog strings; module name differs from the file name. | Fixed in our copy (10/25): text built byte by byte in plain Verilog, same 581 expected words. Fixed by Group 4 (10/25, d53f12d): their updated tb_receipt_calculator.v compiles on Icarus 12 and passes on our SCC unchanged (9 cases, 581 words, 31,254 cycles). |
| 10 | Class | Class emulator in -h mode rewrites both memory csvs every 5 instructions, so make prog takes minutes on long programs (receipt, sensor) at 64 KB. | Open. Results are correct; -b <cycles> mode runs in under a second. |
| 11 | 3 (us) | group3_testcase/README.md lists box_calc at 5,838 cycles; it is now 6,015. GROUP_TEST_ISSUES.md lists array_stats_mul at 506 cycles; it is now 554. | Fixed (10/25): README.md and GROUP_TEST_ISSUES.md both updated. |
| 12 | 3 (us) | max_find_tb.v (also in the class test bank) read our register file and memory array, so it only compiled on our SCC. | Fixed (10/25): top-level ports and scc_out.txt only, 14 checks. inst_mem_v is not checked after HALT (the class memory model drives 0xFFFFFFFF once inst_mem_en drops). Our regression copy adds GTKWave probes under GROUP3_PROBES. |

## Files we added or changed in testbenches/

- `SCC5_sqrt_tb.v`, `SCC5_temp_tb.v`: new, written by us (Group 1 gave a general testbench only).
- `SCC5_bit_packed_physics_updater_tb.v`, `SCC5_array_stats_mul_tb.v`: `SCC_MEM_FILE` names `SCC5_<name>.mem`, the file `make asm` writes.
- `SCC5_sensor_log_analyzer_tb.v`: module renamed to match the file; loads `SCC5_sensor_log_analyzer.mem`.
- `SCC5_receipt_calculator_tb.v`: module renamed to match the file; loads `SCC5_receipt_calculator.mem`; text built without SystemVerilog strings (Icarus 12 crash). Same 581 expected words.
