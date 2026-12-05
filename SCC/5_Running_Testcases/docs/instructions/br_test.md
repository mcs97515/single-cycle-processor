# br_test.asm (br_test_tb)

[All programs](README.md)

Source: [br_test.asm](../../testbenches/br_test.asm), [br_test.mem](../../testbenches/br_test.mem), [br_test.lst](../../testbenches/br_test.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x0 | `MOV R1, #0x0` | `00200000` |  |
| 0x4 | `MOV R5, #0x10` | `00A00010` | return address for the first call |
| 0x8 | `MOV R4, #0x40` | `00800040` | func |
| 0xC | `BR R4` | `C4800000` | 0x0C: call func |
| 0x10 | `ADD R1, R1, #0x1` | `22220001` | 0x10: first return lands here |
| 0x14 | `MOV R5, #0x20` | `00A00020` |  |
| 0x18 | `BR R4` | `C4800000` | 0x18: call func |
| 0x1C | `B bad` | `C0000034` | 0x1C: look-ahead B, must not be taken |
| 0x20 | `ADD R1, R1, #0x10` | `22220010` | 0x20: second return lands here |
| 0x24 | `MOV R6, #0x54` | `00C00054` |  |
| 0x28 | `BR R6, #0x-8` | `C4C0FFF8` | 0x28: to 0x4C (done) |
| 0x2C | `B bad` | `C0000024` | 0x2C |
| 0x30 | `B bad` | `C0000020` | 0x30 |
| 0x34 | `B bad` | `C000001C` | 0x34 |
| 0x38 | `B bad` | `C0000018` | 0x38 |
| 0x3C | `B bad` | `C0000014` | 0x3C |
| 0x40 | `ADD R2, R2, #0x1` | `22440001` | func: 0x40: count calls |
| 0x44 | `BR R5` | `C4A00000` | 0x44: return |
| 0x48 | `B bad` | `C0000008` | 0x48: look-ahead B, must not be taken |
| 0x4C | `HALT` | `D0000000` | done: 0x4C |
| 0x50 | `MOV R1, #0xBAD` | `00200BAD` | bad: 0x50 |
| 0x54 | `HALT` | `D0000000` |  |
