# cp5_div0_imm.asm (cp5_div0_tb)

[All programs](README.md)

Source: [cp5_div0_imm.asm](../../testbenches/cp5_div0_imm.asm), [cp5_div0_imm.mem](../../testbenches/cp5_div0_imm.mem), [cp5_div0_imm.lst](../../testbenches/cp5_div0_imm.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x0 | `MOV R12, #0x12C1` | `018012C1` | MOV32 R12, #0xC12C12C1 (low half); R12 before the divide: must not get a remainder |
| 0x4 | `MOVT R12, #0xC12C` | `0380C12C` | MOV32 R12 (high half) |
| 0x8 | `MOV R5, #0x1234` | `00A01234` | Rd before the divide: must not change |
| 0xC | `MOV R6, #0x800` | `00C00800` |  |
| 0x10 | `STOR R5, R6` | `82AC0000` | marker at 0x800 |
| 0x14 | `MOV R0, #0x64` | `00000064` | dividend 100 |
| 0x18 | `CMP R14, #0x1` | `35DC0001` | flags = 1000 (N): must not change |
| 0x1C | `DIVS R5, R0, #0x0` | `3EA00000` | divide by zero: ERROR, nothing written |
| 0x20 | `STOR R5, R6, #0x4` | `82AC0004` | must never run: 0x804 stays 0 |
| 0x24 | `HALT` | `D0000000` |  |
