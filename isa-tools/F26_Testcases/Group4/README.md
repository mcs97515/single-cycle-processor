## 1. Bubble Sort

**Files:**
- `bubble_sort.asm`
- `tb_bubble_sort.v`

**Description:**

Implements bubble sort on an array of ten 32-bit integers stored in memory beginning at address `0xD500`. The program uses nested loops to compare adjacent elements and swap them when necessary, producing an array sorted in ascending order.

**ISA Coverage:**
- **Data Immediate:** MOV, ADD, SUB, SUBS (via CMP), CLR
- **Data Register:** SUB, SUBS (via CMP)
- **Load/Store:** LOAD, STOR
- **System/Branch:** B, B.cond (EQ, MI), HALT

**Expected Result:**
- Initial array: `[5, 3, 7, 1, 4, 9, 6, 8, 2, 10]`
- Final array: `[1, 2, 3, 4, 5, 6, 7, 8, 9, 10]`
- Testbench verifies all ten sorted elements, 32 STOR operations, and successful HALT.

## 2. Array Statistics and Weighted Checksum

**Files:**
- `array_stats_mul.asm`
- `tb_array_stats_mul.v`

**Description:**

Processes eight integers stored in memory beginning at address `0xD600`. The program computes the sum, minimum, maximum, number of even elements, and a position-weighted checksum using eight microcoded signed multiplication instructions.

**ISA Coverage:**
- **Data Immediate:** MOV, ADD, SUBS (via CMP), AND, CLR
- **Data Register:** MOV, ADD, SUBS (via CMP), MUL
- **Load/Store:** LOAD, STOR
- **System/Branch:** B, B.cond (EQ, NE, MI), HALT
- **Microcode:** Signed register-register MUL, low-word destination writeback, upper-word R12 writeback, and PC stalling during microcode execution

**Expected Result:**

| Memory Address | Computed Value | Expected |
|---|---|---|
| `0xD640` | Sum | 40 |
| `0xD644` | Minimum | 1 |
| `0xD648` | Maximum | 9 |
| `0xD64C` | Even count | 4 |
| `0xD650` | Weighted checksum | 172 (`0xAC`) |

- Testbench verifies all five calculated results, eight MUL low/high-word writebacks, and successful HALT.

## 3. Receipt Calculator

**Files:** `receipt_calculator.asm`, `tb_receipt_calculator.v`

Calculates two quantity-times-price subtotals, optionally adds a 25-cent fee,
and formats subtotals and total as currency. Prices use integer cents. MUL
calculates the bill, DIV extracts digits, PUSH/POP reverse their order, and BR
returns from the shared formatter. All test data and expectations are embedded.

| Case | Check | Expected total | Status |
|---|---|---|---:|
| 0 | 3 x $24.99 + 2 x $4.50 | $83.97 | 0 |
| 1 | Zero quantities | $0.00 | 0 |
| 2 | Leading-zero cents | $12.05 | 0 |
| 3 | Dollar carry and fee | $3.25 | 0 |
| 4 | Maximum accepted amount | $21474836.47 | 0 |
| 5 | Subtotal addition overflow | OVERFLOW | 1 |
| 6 | Fee addition overflow | OVERFLOW | 2 |
| 7 | Product exceeds 32 bits | OVERFLOW | 3 |
| 8 | Product exceeds positive signed range | OVERFLOW | 3 |

**Self-check:** Mismatches are stored at `0x2F04`; verdict at `0x2F08` is
`0x600D` for pass or `0x0BAD` for fail. The independent bench checks 581 words,
including multiply halves, totals, characters, flags and stack balance, and
rejects processor errors/timeouts. Output records begin at `0x2000`; the assembly
header documents the layout. Each character occupies one 32-bit word.

**Coverage:**

- Load/store: LOAD, STOR, PUSH, POP.
- Immediate: MOV, ADD, ADDS, SUBS/CMP, DIV, OR, CLR.
- Register: MOV, MUL, ADDS, SUB, SUBS/CMP. Special: MOVF.
- Control: B, B.cond (EQ, NE, MI, VS), BR, HALT.

VS takes both register and immediate ADDS overflow paths. Stack depth reaches
eight. Register DIV, DIVS, MULS and full/empty stack behavior are not covered.

## Verification Notes

Other groups should run both programs against their own SCC implementations and record their results in the shared Class ISA Coverage/Testbench Checklist spreadsheet.

**Note:** These tests provide meaningful integration coverage of the listed instructions, but do not independently verify every instruction variant or edge case.
