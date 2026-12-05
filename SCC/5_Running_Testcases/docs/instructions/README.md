# Complete Instructions Used

Appendix B of the CP5 report, moved here so it is easier to read and search. Each page lists every instruction a program runs, with its address, full operands, encoding and the comment from the source. The last page lists the instruction words that testbenches drive directly.

| Program | Run by / from | Rows |
|---|---|---|
| [bubble_sort.asm](bubble_sort.md) | bubble_sort_tb | 37 |
| [max_find.asm](max_find.md) | max_find_tb | 40 |
| [cp4_mul.asm](cp4_mul.md) | cp4_mul_tb | 326 |
| [box_calc.asm](box_calc.md) | box_calc_tb, Group 3 CP5 testcase | 190 |
| [br_test.asm](br_test.md) | br_test_tb | 22 |
| [cp5_div.asm](cp5_div.md) | cp5_div_tb | 347 |
| [cp5_div0.asm](cp5_div0.md) | cp5_div0_tb | 11 |
| [cp5_div0_imm.asm](cp5_div0_imm.md) | cp5_div0_tb | 10 |
| [cp5_stack.asm](cp5_stack.md) | cp5_stack_tb | 90 |
| [SCC5_bit_packed_physics_updater.asm](SCC5_bit_packed_physics_updater.md) | Group 2, CP4 program | 64 |
| [SCC5_array_stats_mul.asm](SCC5_array_stats_mul.md) | Group 4, CP4 program | 51 |
| [SCC5_sqrt.asm](SCC5_sqrt.md) | Group 1, CP4 program | 33 |
| [SCC5_temp.asm](SCC5_temp.md) | Group 1, CP5 testcase | 15 |
| [SCC5_sensor_log_analyzer.asm](SCC5_sensor_log_analyzer.md) | Group 2, CP5 testcase | 116 |
| [SCC5_receipt_calculator.asm](SCC5_receipt_calculator.md) | Group 4, CP5 testcase | 150 |
| [mul_microcode.asm](mul_microcode.md) | microcode ROM: multiply and divide | 101 |
| [cp3_loop.asm](cp3_loop.md) | cp3_loop_tb | 14 |
| [cp3_load.asm](cp3_load.md) | cp3_load_tb | 9 |
| [cp2_demo.mem](cp2_demo.md) | cp2_demo_tb, re-run on the CP5 core | 8 |
| [Instruction words driven directly by testbenches](testbench_words.md) | unit testbenches | 11 |
