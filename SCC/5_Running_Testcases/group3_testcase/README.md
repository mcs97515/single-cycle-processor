# Group 3 Testcases

- **Box Calculator** (CP5): `box_calc.asm`, `box_calc_tb.v`
- **Max Find** (CP4 second program): `max_find.asm`, `max_find_tb.v`, described at the end

Both testbenches use only the top-level ports and read `scc_out.txt`, so they run on any group's SCC.

# Box Calculator

## What it does

For six boxes (length, width, height), the program computes:

| Result | How | Instructions |
|---|---|---|
| Volume, L x W x H | two multiplies | MUL (register form) |
| Surface area, 2(LW + LH + WH) | three multiplies, adds, shift | MUL, ADD, LSL |
| Weight, volume x 3 | multiply by an immediate, V shows overflow | MULS (immediate form) |
| Status bits | cube, weight overflow, area > 1000, volume >= 2^31 | ORS, ANDS, SAVF, MOVF |

It also builds a summary: the largest and smallest volume (unsigned) and which box they belong to, the total volume and how many times the total carried out of 32 bits, how many boxes have an area over 1000 or a volume over 1,000,000, and an XOR checksum of every result.

## Self-check

The program checks its own results in three ways:

1. Each volume is computed a second time by repeated addition and compared with the multiply.
2. Each box's four results are compared with an expected table stored in the program (0x1100).
3. The nine summary words are compared with an expected summary (0x1340).

It stores the number of mismatches at **0x1324** and its verdict at **0x1328**: **0x600D** when everything matches, **0x0BAD** otherwise. The expected tables come from the class emulator, which gives 0x600D for this program.

## Memory map

| Address | Contents |
|---|---|
| 0x1000 | number of boxes (6), then L, W, H for each box |
| 0x1100 | expected results, 16 bytes per box: volume, area, weight, status |
| 0x1200 | computed results, same layout |
| 0x1300 | computed summary (9 words) |
| 0x1324 | mismatch count (0 expected) |
| 0x1328 | verdict: 0x600D pass, 0x0BAD fail |
| 0x1340 | expected summary (9 words) |

All data is below 0x4000, so the class emulator runs it with its default memory size.

## Expected results

| Box | L, W, H | Volume | Area | Weight | Status |
|---|---|---|---|---|---|
| 0 | 2, 3, 4 | 0x18 (24) | 0x34 (52) | 0x48 (72) | 0x0 |
| 1 | 5, 5, 5 | 0x7D (125) | 0x96 (150) | 0x177 (375) | 0x1 cube |
| 2 | 10, 1, 7 | 0x46 (70) | 0xAE (174) | 0xD2 (210) | 0x0 |
| 3 | 1000, 1000, 3 | 0x2DC6C0 | 0x1EB360 | 0x895440 | 0x4 large area |
| 4 | 2000, 2000, 600 | 0x8F0D1800 | 0xC35000 | 0xAD274800 | 0xE overflow, large area, bit 31 |
| 5 | 3000, 3000, 250 | 0x861C4680 | 0x1406F40 | 0x9254D380 | 0xE overflow, large area, bit 31 |

| Summary | Value |
|---|---|
| Largest volume, box | 0x8F0D1800, box 4 |
| Smallest volume, box | 0x18, box 0 |
| Total volume (low 32 bits), carries | 0x1557261B, 1 |
| Boxes with area > 1000 | 3 |
| Boxes with volume > 1,000,000 | 3 |
| Checksum | 0x375BDA67 |

## ISA coverage

Besides MUL and MULS in both forms, the program uses instructions and conditions that the coverage sheet had not covered yet: SET, MOVT, MOVF, SAVF, ADDS (register form), ANDS (register form), ORS (immediate and register forms), XORS (register form), XOR (register form), and the conditions HI, LS, HS, LO, VC, GT, LE and PL. The unsigned compares follow ISA F2026.3, where CMP sets C as the carry out (C = 1 when a >= b, unsigned).

## Running it

1. Assemble to `output.mem`: `python assembler.py box_calc.asm instructions.json`
2. Simulate `box_calc_tb.v` with your SCC sources. The testbench only uses the top-level ports. It waits for HALT, reads `scc_out.txt` (written by the memory model on HALT) and checks 35 words, including the program's own verdict.
3. To load a file with another name, define `SCC_MEM_FILE`, for example `iverilog -DSCC_MEM_FILE=\"box_calc.mem\" ...`

Our SCC runs it in 6,015 cycles. On the class emulator it takes about 2 to 3 minutes (headless mode), so give it time before assuming it has stopped.

# Max Find

## What it does

One pass over a signed, unsorted array of 10 words at 0x400 (23, -5, 42, 8, -31, 99, 0, 15, -2, 61) finds the largest value, where it is, the smallest value and the sum. The running max changes as the loop walks the array (23, then 42, then 99), and the negative values make the signed compares (B.le, B.ge) matter.

| Address | Result | Expected |
|---|---|---|
| 0x800 | max | 99 |
| 0x804 | index of max | 5 |
| 0x808 | min | -31 |
| 0x80C | sum | 210 |

Instructions: MOV (immediate and register), LOAD, STOR, LSL, ADD (immediate and register), CLR, CMP, B, B.eq, B.le, B.ge, HALT.

## Self-check

`max_find_tb.v` waits for HALT, then checks:

1. The program reaches HALT (halt_f) with err_f = 2'b01. inst_mem_v is not checked after HALT, since the class memory model drives it to 0xFFFFFFFF once inst_mem_en drops.
2. The four results match the class emulator's values above.
3. The same four results, worked out again in the testbench from the array in `scc_out.txt`.
4. The array in `scc_out.txt` is the one the program started with.

It ends with `MAX FIND TEST PASSED` or `MAX FIND TEST FAILED`. Changing a[5] from 99 to 98, or making the max compare unsigned (B.ls instead of B.le), makes it report FAIL.

## Running it

1. Assemble to `output.mem`: `python assembler.py max_find.asm instructions.json`
2. Simulate `max_find_tb.v` with your SCC sources. To load a file with another name, define `SCC_MEM_FILE`.

Our SCC runs it in 113 cycles. All data is below 0x4000, so the class emulator runs it with its default memory size.
