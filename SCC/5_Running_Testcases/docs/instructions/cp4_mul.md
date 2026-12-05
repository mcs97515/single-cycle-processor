# cp4_mul.asm (cp4_mul_tb)

[All programs](README.md)

Source: [cp4_mul.asm](../../testbenches/cp4_mul.asm), [cp4_mul.mem](../../testbenches/cp4_mul.mem), [cp4_mul.lst](../../testbenches/cp4_mul.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x0 | `MOV R6, #0x6060` | `00C06060` | MOV32 R6, #0x60606060 (low half); sentinels: must survive every multiply |
| 0x4 | `MOVT R6, #0x6060` | `02C06060` | MOV32 R6 (high half) |
| 0x8 | `MOV R7, #0x7070` | `00E07070` | MOV32 R7, #0x70707070 (low half) |
| 0xC | `MOVT R7, #0x7070` | `02E07070` | MOV32 R7 (high half) |
| 0x10 | `MOV R8, #0x8080` | `01008080` | MOV32 R8, #0x80808080 (low half) |
| 0x14 | `MOVT R8, #0x8080` | `03008080` | MOV32 R8 (high half) |
| 0x18 | `MOV R9, #0x9090` | `01209090` | MOV32 R9, #0x90909090 (low half) |
| 0x1C | `MOVT R9, #0x9090` | `03209090` | MOV32 R9 (high half) |
| 0x20 | `MOV R10, #0xA0A0` | `0140A0A0` | MOV32 R10, #0xA0A0A0A0 (low half) |
| 0x24 | `MOVT R10, #0xA0A0` | `0340A0A0` | MOV32 R10 (high half) |
| 0x28 | `MOV R11, #0xB0B0` | `0160B0B0` | MOV32 R11, #0xB0B0B0B0 (low half) |
| 0x2C | `MOVT R11, #0xB0B0` | `0360B0B0` | MOV32 R11 (high half) |
| 0x30 | `MOV R13, #0xD0D0` | `01A0D0D0` | MOV32 R13, #0xD0D0D0D0 (low half) |
| 0x34 | `MOVT R13, #0xD0D0` | `03A0D0D0` | MOV32 R13 (high half) |
| 0x38 | `MOV R15, #0xF0F0` | `01E0F0F0` | MOV32 R15, #0xF0F0F0F0 (low half) |
| 0x3C | `MOVT R15, #0xF0F0` | `03E0F0F0` | MOV32 R15 (high half) |
| 0x40 | `MOV R5, #0x800` | `00A00800` | record pointer (past the code, which ends ~0x518) |
| 0x44 | `MOV R0, #0x3` | `00000003` | MOV32 R0, #0x3 (low half) |
| 0x48 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x4C | `MOV R1, #0x7` | `00200007` | MOV32 R1, #0x7 (low half) |
| 0x50 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x54 | `MUL R2, R0, R1` | `60402000` |  |
| 0x58 | `MOVF R4` | `0C800000` |  |
| 0x5C | `STOR R2, R5` | `824A0000` |  |
| 0x60 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x64 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x68 | `MOV R3, #0x1` | `00600001` |  |
| 0x6C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x70 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x74 | `MOV R0, #0x3` | `00000003` | MOV32 R0, #0x3 (low half) |
| 0x78 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x7C | `MUL R2, R0, #0x7` | `20400007` |  |
| 0x80 | `MOVF R4` | `0C800000` |  |
| 0x84 | `STOR R2, R5` | `824A0000` |  |
| 0x88 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x8C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x90 | `MOV R3, #0x2` | `00600002` |  |
| 0x94 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x98 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x9C | `MOV R0, #0x3` | `00000003` | MOV32 R0, #0x3 (low half) |
| 0xA0 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0xA4 | `MOV R1, #0x7` | `00200007` | MOV32 R1, #0x7 (low half) |
| 0xA8 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0xAC | `MULS R2, R0, R1` | `70402000` |  |
| 0xB0 | `MOVF R4` | `0C800000` |  |
| 0xB4 | `STOR R2, R5` | `824A0000` |  |
| 0xB8 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0xBC | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0xC0 | `MOV R3, #0x3` | `00600003` |  |
| 0xC4 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0xC8 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0xCC | `MOV R0, #0x3` | `00000003` | MOV32 R0, #0x3 (low half) |
| 0xD0 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0xD4 | `MULS R2, R0, #0x7` | `30400007` |  |
| 0xD8 | `MOVF R4` | `0C800000` |  |
| 0xDC | `STOR R2, R5` | `824A0000` |  |
| 0xE0 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0xE4 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0xE8 | `MOV R3, #0x4` | `00600004` |  |
| 0xEC | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0xF0 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0xF4 | `MOV R0, #0x0` | `00000000` | MOV32 R0, #0x0 (low half) |
| 0xF8 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0xFC | `MOV R1, #0x64` | `00200064` | MOV32 R1, #0x64 (low half) |
| 0x100 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x104 | `MUL R2, R0, R1` | `60402000` |  |
| 0x108 | `MOVF R4` | `0C800000` |  |
| 0x10C | `STOR R2, R5` | `824A0000` |  |
| 0x110 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x114 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x118 | `MOV R3, #0x5` | `00600005` |  |
| 0x11C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x120 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x124 | `MOV R0, #0x7` | `00000007` | MOV32 R0, #0x7 (low half) |
| 0x128 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x12C | `MOV R1, #0x0` | `00200000` | MOV32 R1, #0x0 (low half) |
| 0x130 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x134 | `MUL R2, R0, R1` | `60402000` |  |
| 0x138 | `MOVF R4` | `0C800000` |  |
| 0x13C | `STOR R2, R5` | `824A0000` |  |
| 0x140 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x144 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x148 | `MOV R3, #0x6` | `00600006` |  |
| 0x14C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x150 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x154 | `MOV R0, #0x7` | `00000007` | MOV32 R0, #0x7 (low half) |
| 0x158 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x15C | `MOV R1, #0x0` | `00200000` | MOV32 R1, #0x0 (low half) |
| 0x160 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x164 | `MULS R2, R0, R1` | `70402000` |  |
| 0x168 | `MOVF R4` | `0C800000` |  |
| 0x16C | `STOR R2, R5` | `824A0000` |  |
| 0x170 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x174 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x178 | `MOV R3, #0x7` | `00600007` |  |
| 0x17C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x180 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x184 | `MOV R0, #0x0` | `00000000` | MOV32 R0, #0x0 (low half) |
| 0x188 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x18C | `MUL R2, R0, #0x64` | `20400064` |  |
| 0x190 | `MOVF R4` | `0C800000` |  |
| 0x194 | `STOR R2, R5` | `824A0000` |  |
| 0x198 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x19C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x1A0 | `MOV R3, #0x8` | `00600008` |  |
| 0x1A4 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x1A8 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x1AC | `MOV R0, #0x0` | `00000000` | MOV32 R0, #0x0 (low half) |
| 0x1B0 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x1B4 | `MULS R2, R0, #0x64` | `30400064` |  |
| 0x1B8 | `MOVF R4` | `0C800000` |  |
| 0x1BC | `STOR R2, R5` | `824A0000` |  |
| 0x1C0 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x1C4 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x1C8 | `MOV R3, #0x9` | `00600009` |  |
| 0x1CC | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x1D0 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x1D4 | `MOV R0, #0xFFFF` | `0000FFFF` | MOV32 R0, #0xFFFFFFFF (low half) |
| 0x1D8 | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x1DC | `MOV R1, #0x2` | `00200002` | MOV32 R1, #0x2 (low half) |
| 0x1E0 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x1E4 | `MUL R2, R0, R1` | `60402000` |  |
| 0x1E8 | `MOVF R4` | `0C800000` |  |
| 0x1EC | `STOR R2, R5` | `824A0000` |  |
| 0x1F0 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x1F4 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x1F8 | `MOV R3, #0xA` | `0060000A` |  |
| 0x1FC | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x200 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x204 | `MOV R0, #0xFFFF` | `0000FFFF` | MOV32 R0, #0xFFFFFFFF (low half) |
| 0x208 | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x20C | `MOV R1, #0x2` | `00200002` | MOV32 R1, #0x2 (low half) |
| 0x210 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x214 | `MULS R2, R0, R1` | `70402000` |  |
| 0x218 | `MOVF R4` | `0C800000` |  |
| 0x21C | `STOR R2, R5` | `824A0000` |  |
| 0x220 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x224 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x228 | `MOV R3, #0xB` | `0060000B` |  |
| 0x22C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x230 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x234 | `MOV R0, #0xFFFF` | `0000FFFF` | MOV32 R0, #0xFFFFFFFF (low half) |
| 0x238 | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x23C | `MUL R2, R0, #0x2` | `20400002` |  |
| 0x240 | `MOVF R4` | `0C800000` |  |
| 0x244 | `STOR R2, R5` | `824A0000` |  |
| 0x248 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x24C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x250 | `MOV R3, #0xC` | `0060000C` |  |
| 0x254 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x258 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x25C | `MOV R0, #0xFFFF` | `0000FFFF` | MOV32 R0, #0xFFFFFFFF (low half) |
| 0x260 | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x264 | `MULS R2, R0, #0x2` | `30400002` |  |
| 0x268 | `MOVF R4` | `0C800000` |  |
| 0x26C | `STOR R2, R5` | `824A0000` |  |
| 0x270 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x274 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x278 | `MOV R3, #0xD` | `0060000D` |  |
| 0x27C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x280 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x284 | `MOV R0, #0x2` | `00000002` | MOV32 R0, #0x2 (low half) |
| 0x288 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x28C | `MOV R1, #0xFFFF` | `0020FFFF` | MOV32 R1, #0xFFFFFFFF (low half) |
| 0x290 | `MOVT R1, #0xFFFF` | `0220FFFF` | MOV32 R1 (high half) |
| 0x294 | `MUL R2, R0, R1` | `60402000` |  |
| 0x298 | `MOVF R4` | `0C800000` |  |
| 0x29C | `STOR R2, R5` | `824A0000` |  |
| 0x2A0 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x2A4 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x2A8 | `MOV R3, #0xE` | `0060000E` |  |
| 0x2AC | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x2B0 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x2B4 | `MOV R0, #0x2` | `00000002` | MOV32 R0, #0x2 (low half) |
| 0x2B8 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x2BC | `MULS R2, R0, #0x-3` | `3040FFFD` |  |
| 0x2C0 | `MOVF R4` | `0C800000` |  |
| 0x2C4 | `STOR R2, R5` | `824A0000` |  |
| 0x2C8 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x2CC | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x2D0 | `MOV R3, #0xF` | `0060000F` |  |
| 0x2D4 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x2D8 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x2DC | `MOV R0, #0xFFFF` | `0000FFFF` | MOV32 R0, #0xFFFFFFFF (low half) |
| 0x2E0 | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x2E4 | `MOV R1, #0xFFFF` | `0020FFFF` | MOV32 R1, #0xFFFFFFFF (low half) |
| 0x2E8 | `MOVT R1, #0xFFFF` | `0220FFFF` | MOV32 R1 (high half) |
| 0x2EC | `MUL R2, R0, R1` | `60402000` |  |
| 0x2F0 | `MOVF R4` | `0C800000` |  |
| 0x2F4 | `STOR R2, R5` | `824A0000` |  |
| 0x2F8 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x2FC | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x300 | `MOV R3, #0x10` | `00600010` |  |
| 0x304 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x308 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x30C | `MOV R0, #0xFFFF` | `0000FFFF` | MOV32 R0, #0xFFFFFFFF (low half) |
| 0x310 | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x314 | `MOV R1, #0xFFFF` | `0020FFFF` | MOV32 R1, #0xFFFFFFFF (low half) |
| 0x318 | `MOVT R1, #0xFFFF` | `0220FFFF` | MOV32 R1 (high half) |
| 0x31C | `MULS R2, R0, R1` | `70402000` |  |
| 0x320 | `MOVF R4` | `0C800000` |  |
| 0x324 | `STOR R2, R5` | `824A0000` |  |
| 0x328 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x32C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x330 | `MOV R3, #0x11` | `00600011` |  |
| 0x334 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x338 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x33C | `MOV R0, #0x0` | `00000000` | MOV32 R0, #0x10000 (low half) |
| 0x340 | `MOVT R0, #0x1` | `02000001` | MOV32 R0 (high half) |
| 0x344 | `MOV R1, #0x0` | `00200000` | MOV32 R1, #0x10000 (low half) |
| 0x348 | `MOVT R1, #0x1` | `02200001` | MOV32 R1 (high half) |
| 0x34C | `MULS R2, R0, R1` | `70402000` |  |
| 0x350 | `MOVF R4` | `0C800000` |  |
| 0x354 | `STOR R2, R5` | `824A0000` |  |
| 0x358 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x35C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x360 | `MOV R3, #0x12` | `00600012` |  |
| 0x364 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x368 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x36C | `MOV R0, #0xFFFF` | `0000FFFF` | MOV32 R0, #0x7FFFFFFF (low half) |
| 0x370 | `MOVT R0, #0x7FFF` | `02007FFF` | MOV32 R0 (high half) |
| 0x374 | `MOV R1, #0x2` | `00200002` | MOV32 R1, #0x2 (low half) |
| 0x378 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x37C | `MULS R2, R0, R1` | `70402000` |  |
| 0x380 | `MOVF R4` | `0C800000` |  |
| 0x384 | `STOR R2, R5` | `824A0000` |  |
| 0x388 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x38C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x390 | `MOV R3, #0x13` | `00600013` |  |
| 0x394 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x398 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x39C | `MOV R0, #0x5678` | `00005678` | MOV32 R0, #0x12345678 (low half) |
| 0x3A0 | `MOVT R0, #0x1234` | `02001234` | MOV32 R0 (high half) |
| 0x3A4 | `MOV R1, #0xDEF0` | `0020DEF0` | MOV32 R1, #0x9ABCDEF0 (low half) |
| 0x3A8 | `MOVT R1, #0x9ABC` | `02209ABC` | MOV32 R1 (high half) |
| 0x3AC | `MUL R2, R0, R1` | `60402000` |  |
| 0x3B0 | `MOVF R4` | `0C800000` |  |
| 0x3B4 | `STOR R2, R5` | `824A0000` |  |
| 0x3B8 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x3BC | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x3C0 | `MOV R3, #0x14` | `00600014` |  |
| 0x3C4 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x3C8 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x3CC | `MOV R0, #0x3` | `00000003` |  |
| 0x3D0 | `MOV R1, #0x7` | `00200007` |  |
| 0x3D4 | `CMP R14, #0x1` | `35DC0001` |  |
| 0x3D8 | `MUL R2, R0, R1` | `60402000` |  |
| 0x3DC | `MOVF R4` | `0C800000` |  |
| 0x3E0 | `STOR R2, R5` | `824A0000` |  |
| 0x3E4 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x3E8 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x3EC | `MOV R3, #0x15` | `00600015` |  |
| 0x3F0 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x3F4 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x3F8 | `MOV R0, #0x5` | `00000005` |  |
| 0x3FC | `MOV R1, #0x9` | `00200009` |  |
| 0x400 | `MUL R0, R0, R1` | `60002000` |  |
| 0x404 | `MOV R2, R0` | `40400000` |  |
| 0x408 | `MOVF R4` | `0C800000` |  |
| 0x40C | `STOR R2, R5` | `824A0000` |  |
| 0x410 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x414 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x418 | `MOV R3, #0x16` | `00600016` |  |
| 0x41C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x420 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x424 | `MOV R0, #0xFFFF` | `0000FFFF` | MOV32 R0, #0xFFFFFFFF (low half) |
| 0x428 | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x42C | `MOV R1, #0x4` | `00200004` |  |
| 0x430 | `MUL R12, R0, R1` | `61802000` |  |
| 0x434 | `MOV R2, R12` | `40580000` |  |
| 0x438 | `MOVF R4` | `0C800000` |  |
| 0x43C | `STOR R2, R5` | `824A0000` |  |
| 0x440 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x444 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x448 | `MOV R3, #0x17` | `00600017` |  |
| 0x44C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x450 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x454 | `MOV R0, #0x6` | `00000006` |  |
| 0x458 | `MOV R1, #0x7` | `00200007` |  |
| 0x45C | `MUL R2, R0, R1` | `60402000` |  |
| 0x460 | `B after_poison` | `C0000008` |  |
| 0x464 | `MOV R2, #0xBAD` | `00400BAD` | poison: must never execute |
| 0x468 | `MOVF R4` | `0C800000` | after_poison: |
| 0x46C | `STOR R2, R5` | `824A0000` |  |
| 0x470 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x474 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x478 | `MOV R3, #0x18` | `00600018` |  |
| 0x47C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x480 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x484 | `MOV R0, #0x7` | `00000007` |  |
| 0x488 | `MULS R2, R0, #0x0` | `30400000` |  |
| 0x48C | `MOVF R4` | `0C800000` |  |
| 0x490 | `STOR R2, R5` | `824A0000` |  |
| 0x494 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x498 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x49C | `MOV R3, #0x19` | `00600019` |  |
| 0x4A0 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x4A4 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x4A8 | `MOV R0, #0x7` | `00000007` |  |
| 0x4AC | `MUL R2, R0, #0x0` | `20400000` |  |
| 0x4B0 | `MOVF R4` | `0C800000` |  |
| 0x4B4 | `STOR R2, R5` | `824A0000` |  |
| 0x4B8 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x4BC | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x4C0 | `MOV R3, #0x1A` | `0060001A` |  |
| 0x4C4 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x4C8 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x4CC | `MOV R0, #0x7` | `00000007` |  |
| 0x4D0 | `MULS R2, R0, #0x-1` | `3040FFFF` |  |
| 0x4D4 | `MOVF R4` | `0C800000` |  |
| 0x4D8 | `STOR R2, R5` | `824A0000` |  |
| 0x4DC | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x4E0 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x4E4 | `MOV R3, #0x1B` | `0060001B` |  |
| 0x4E8 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x4EC | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x4F0 | `MOV R0, #0x7` | `00000007` |  |
| 0x4F4 | `MUL R2, R0, #0x-1` | `2040FFFF` |  |
| 0x4F8 | `MOVF R4` | `0C800000` |  |
| 0x4FC | `STOR R2, R5` | `824A0000` |  |
| 0x500 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x504 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x508 | `MOV R3, #0x1C` | `0060001C` |  |
| 0x50C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x510 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x514 | `HALT` | `D0000000` |  |
