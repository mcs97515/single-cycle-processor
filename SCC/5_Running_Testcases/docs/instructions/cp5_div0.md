# cp5_div0.asm (cp5_div0_tb)

[All programs](README.md)

Source: [cp5_div0.asm](../../testbenches/cp5_div0.asm), [cp5_div0.mem](../../testbenches/cp5_div0.mem), [cp5_div0.lst](../../testbenches/cp5_div0.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x0 | `MOV R12, #0x12C1` | `018012C1` | MOV32 R12, #0xC12C12C1 (low half); R12 before the divide: must not get a remainder |
| 0x4 | `MOVT R12, #0xC12C` | `0380C12C` | MOV32 R12 (high half) |
| 0x8 | `MOV R5, #0x1234` | `00A01234` | Rd before the divide: must not change |
| 0xC | `MOV R6, #0x800` | `00C00800` |  |
| 0x10 | `STOR R5, R6` | `82AC0000` | marker at 0x800 |
| 0x14 | `MOV R0, #0x64` | `00000064` | dividend 100 |
| 0x18 | `MOV R1, #0x0` | `00200000` | divisor register = 0 |
| 0x1C | `CMP R14, #0x1` | `35DC0001` | flags = 1000 (N): must not change |
| 0x20 | `DIV R5, R0, R1` | `6EA02000` | divide by zero: ERROR, nothing written |
| 0x24 | `STOR R5, R6, #0x4` | `82AC0004` | must never run: 0x804 stays 0 |
| 0x28 | `HALT` | `D0000000` |  |
