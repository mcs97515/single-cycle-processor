# cp5_div.asm (cp5_div_tb)

[All programs](README.md)

Source: [cp5_div.asm](../../testbenches/cp5_div.asm), [cp5_div.mem](../../testbenches/cp5_div.mem), [cp5_div.lst](../../testbenches/cp5_div.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x0 | `MOV R6, #0x6666` | `00C06666` | MOV32 R6, #0x66666666 (low half); sentinel |
| 0x4 | `MOVT R6, #0x6666` | `02C06666` | MOV32 R6 (high half) |
| 0x8 | `MOV R7, #0x7777` | `00E07777` | MOV32 R7, #0x77777777 (low half); sentinel |
| 0xC | `MOVT R7, #0x7777` | `02E07777` | MOV32 R7 (high half) |
| 0x10 | `MOV R8, #0x8888` | `01008888` | MOV32 R8, #0x88888888 (low half); sentinel |
| 0x14 | `MOVT R8, #0x8888` | `03008888` | MOV32 R8 (high half) |
| 0x18 | `MOV R9, #0x9999` | `01209999` | MOV32 R9, #0x99999999 (low half); sentinel |
| 0x1C | `MOVT R9, #0x9999` | `03209999` | MOV32 R9 (high half) |
| 0x20 | `MOV R10, #0xAAAA` | `0140AAAA` | MOV32 R10, #0xAAAAAAAA (low half); sentinel |
| 0x24 | `MOVT R10, #0xAAAA` | `0340AAAA` | MOV32 R10 (high half) |
| 0x28 | `MOV R11, #0xBBBB` | `0160BBBB` | MOV32 R11, #0xBBBBBBBB (low half); sentinel |
| 0x2C | `MOVT R11, #0xBBBB` | `0360BBBB` | MOV32 R11 (high half) |
| 0x30 | `MOV R5, #0x1000` | `00A01000` | record pointer |
| 0x34 | `MOV R0, #0x7` | `00000007` | MOV32 R0, #0x7 (low half) |
| 0x38 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x3C | `MOV R1, #0x2` | `00200002` | MOV32 R1, #0x2 (low half) |
| 0x40 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x44 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x48 | `DIV R2, R0, R1` | `6E402000` |  |
| 0x4C | `MOVF R4` | `0C800000` |  |
| 0x50 | `STOR R2, R5` | `824A0000` |  |
| 0x54 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x58 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x5C | `MOV R3, #0x1` | `00600001` |  |
| 0x60 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x64 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x68 | `MOV R0, #0xFFF9` | `0000FFF9` | MOV32 R0, #0xFFFFFFF9 (low half) |
| 0x6C | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x70 | `MOV R1, #0x2` | `00200002` | MOV32 R1, #0x2 (low half) |
| 0x74 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x78 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x7C | `DIV R2, R0, R1` | `6E402000` |  |
| 0x80 | `MOVF R4` | `0C800000` |  |
| 0x84 | `STOR R2, R5` | `824A0000` |  |
| 0x88 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x8C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x90 | `MOV R3, #0x2` | `00600002` |  |
| 0x94 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x98 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x9C | `MOV R0, #0x7` | `00000007` | MOV32 R0, #0x7 (low half) |
| 0xA0 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0xA4 | `MOV R1, #0xFFFE` | `0020FFFE` | MOV32 R1, #0xFFFFFFFE (low half) |
| 0xA8 | `MOVT R1, #0xFFFF` | `0220FFFF` | MOV32 R1 (high half) |
| 0xAC | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0xB0 | `DIV R2, R0, R1` | `6E402000` |  |
| 0xB4 | `MOVF R4` | `0C800000` |  |
| 0xB8 | `STOR R2, R5` | `824A0000` |  |
| 0xBC | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0xC0 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0xC4 | `MOV R3, #0x3` | `00600003` |  |
| 0xC8 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0xCC | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0xD0 | `MOV R0, #0xFFF9` | `0000FFF9` | MOV32 R0, #0xFFFFFFF9 (low half) |
| 0xD4 | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0xD8 | `MOV R1, #0xFFFE` | `0020FFFE` | MOV32 R1, #0xFFFFFFFE (low half) |
| 0xDC | `MOVT R1, #0xFFFF` | `0220FFFF` | MOV32 R1 (high half) |
| 0xE0 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0xE4 | `DIV R2, R0, R1` | `6E402000` |  |
| 0xE8 | `MOVF R4` | `0C800000` |  |
| 0xEC | `STOR R2, R5` | `824A0000` |  |
| 0xF0 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0xF4 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0xF8 | `MOV R3, #0x4` | `00600004` |  |
| 0xFC | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x100 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x104 | `MOV R0, #0x64` | `00000064` | MOV32 R0, #0x64 (low half) |
| 0x108 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x10C | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x110 | `DIV R2, R0, #0x-7` | `2E40FFF9` |  |
| 0x114 | `MOVF R4` | `0C800000` |  |
| 0x118 | `STOR R2, R5` | `824A0000` |  |
| 0x11C | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x120 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x124 | `MOV R3, #0x5` | `00600005` |  |
| 0x128 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x12C | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x130 | `MOV R0, #0x64` | `00000064` | MOV32 R0, #0x64 (low half) |
| 0x134 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x138 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x13C | `DIV R2, R0, #0x7` | `2E400007` |  |
| 0x140 | `MOVF R4` | `0C800000` |  |
| 0x144 | `STOR R2, R5` | `824A0000` |  |
| 0x148 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x14C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x150 | `MOV R3, #0x6` | `00600006` |  |
| 0x154 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x158 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x15C | `MOV R0, #0x3` | `00000003` | MOV32 R0, #0x3 (low half) |
| 0x160 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x164 | `MOV R1, #0x7` | `00200007` | MOV32 R1, #0x7 (low half) |
| 0x168 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x16C | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x170 | `DIV R2, R0, R1` | `6E402000` |  |
| 0x174 | `MOVF R4` | `0C800000` |  |
| 0x178 | `STOR R2, R5` | `824A0000` |  |
| 0x17C | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x180 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x184 | `MOV R3, #0x7` | `00600007` |  |
| 0x188 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x18C | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x190 | `MOV R0, #0xFFFD` | `0000FFFD` | MOV32 R0, #0xFFFFFFFD (low half) |
| 0x194 | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x198 | `MOV R1, #0x7` | `00200007` | MOV32 R1, #0x7 (low half) |
| 0x19C | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x1A0 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x1A4 | `DIV R2, R0, R1` | `6E402000` |  |
| 0x1A8 | `MOVF R4` | `0C800000` |  |
| 0x1AC | `STOR R2, R5` | `824A0000` |  |
| 0x1B0 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x1B4 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x1B8 | `MOV R3, #0x8` | `00600008` |  |
| 0x1BC | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x1C0 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x1C4 | `MOV R0, #0xFFFF` | `0000FFFF` | MOV32 R0, #0x7FFFFFFF (low half) |
| 0x1C8 | `MOVT R0, #0x7FFF` | `02007FFF` | MOV32 R0 (high half) |
| 0x1CC | `MOV R1, #0x3` | `00200003` | MOV32 R1, #0x3 (low half) |
| 0x1D0 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x1D4 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x1D8 | `DIV R2, R0, R1` | `6E402000` |  |
| 0x1DC | `MOVF R4` | `0C800000` |  |
| 0x1E0 | `STOR R2, R5` | `824A0000` |  |
| 0x1E4 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x1E8 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x1EC | `MOV R3, #0x9` | `00600009` |  |
| 0x1F0 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x1F4 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x1F8 | `MOV R0, #0xFFFF` | `0000FFFF` | MOV32 R0, #0xFFFFFFFF (low half) |
| 0x1FC | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x200 | `MOV R1, #0xFFFF` | `0020FFFF` | MOV32 R1, #0x7FFFFFFF (low half) |
| 0x204 | `MOVT R1, #0x7FFF` | `02207FFF` | MOV32 R1 (high half) |
| 0x208 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x20C | `DIV R2, R0, R1` | `6E402000` |  |
| 0x210 | `MOVF R4` | `0C800000` |  |
| 0x214 | `STOR R2, R5` | `824A0000` |  |
| 0x218 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x21C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x220 | `MOV R3, #0xA` | `0060000A` |  |
| 0x224 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x228 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x22C | `MOV R0, #0x0` | `00000000` | MOV32 R0, #0x80000000 (low half) |
| 0x230 | `MOVT R0, #0x8000` | `02008000` | MOV32 R0 (high half) |
| 0x234 | `MOV R1, #0x0` | `00200000` | MOV32 R1, #0x80000000 (low half) |
| 0x238 | `MOVT R1, #0x8000` | `02208000` | MOV32 R1 (high half) |
| 0x23C | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x240 | `DIV R2, R0, R1` | `6E402000` |  |
| 0x244 | `MOVF R4` | `0C800000` |  |
| 0x248 | `STOR R2, R5` | `824A0000` |  |
| 0x24C | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x250 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x254 | `MOV R3, #0xB` | `0060000B` |  |
| 0x258 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x25C | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x260 | `MOV R0, #0x0` | `00000000` | MOV32 R0, #0x80000000 (low half) |
| 0x264 | `MOVT R0, #0x8000` | `02008000` | MOV32 R0 (high half) |
| 0x268 | `MOV R1, #0x2` | `00200002` | MOV32 R1, #0x2 (low half) |
| 0x26C | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x270 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x274 | `DIV R2, R0, R1` | `6E402000` |  |
| 0x278 | `MOVF R4` | `0C800000` |  |
| 0x27C | `STOR R2, R5` | `824A0000` |  |
| 0x280 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x284 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x288 | `MOV R3, #0xC` | `0060000C` |  |
| 0x28C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x290 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x294 | `MOV R0, #0x614E` | `0000614E` | MOV32 R0, #0xBC614E (low half) |
| 0x298 | `MOVT R0, #0xBC` | `020000BC` | MOV32 R0 (high half) |
| 0x29C | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x2A0 | `DIV R2, R0, #0x7FFF` | `2E407FFF` |  |
| 0x2A4 | `MOVF R4` | `0C800000` |  |
| 0x2A8 | `STOR R2, R5` | `824A0000` |  |
| 0x2AC | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x2B0 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x2B4 | `MOV R3, #0xD` | `0060000D` |  |
| 0x2B8 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x2BC | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x2C0 | `MOV R0, #0x9` | `00000009` | MOV32 R0, #0x9 (low half) |
| 0x2C4 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x2C8 | `MOV R1, #0x4` | `00200004` | MOV32 R1, #0x4 (low half) |
| 0x2CC | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x2D0 | `MOV R3, #0x5` | `00600005` |  |
| 0x2D4 | `CMP R3, #0x2` | `35C60002` | flags = 0010 (C: 5 >= 2) |
| 0x2D8 | `DIV R2, R0, R1` | `6E402000` |  |
| 0x2DC | `MOVF R4` | `0C800000` |  |
| 0x2E0 | `STOR R2, R5` | `824A0000` |  |
| 0x2E4 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x2E8 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x2EC | `MOV R3, #0xE` | `0060000E` |  |
| 0x2F0 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x2F4 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x2F8 | `MOV R0, #0x0` | `00000000` | MOV32 R0, #0x80000000 (low half) |
| 0x2FC | `MOVT R0, #0x8000` | `02008000` | MOV32 R0 (high half) |
| 0x300 | `MOV R1, #0xFFFF` | `0020FFFF` | MOV32 R1, #0xFFFFFFFF (low half) |
| 0x304 | `MOVT R1, #0xFFFF` | `0220FFFF` | MOV32 R1 (high half) |
| 0x308 | `CMP R14, #0x1` | `35DC0001` | flags = 1000 (N, and C = 0 since 0 < 1) |
| 0x30C | `DIV R2, R0, R1` | `6E402000` |  |
| 0x310 | `MOVF R4` | `0C800000` |  |
| 0x314 | `STOR R2, R5` | `824A0000` |  |
| 0x318 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x31C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x320 | `MOV R3, #0xF` | `0060000F` |  |
| 0x324 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x328 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x32C | `MOV R0, #0x0` | `00000000` | MOV32 R0, #0x80000000 (low half) |
| 0x330 | `MOVT R0, #0x8000` | `02008000` | MOV32 R0 (high half) |
| 0x334 | `MOV R1, #0xFFFF` | `0020FFFF` | MOV32 R1, #0xFFFFFFFF (low half) |
| 0x338 | `MOVT R1, #0xFFFF` | `0220FFFF` | MOV32 R1 (high half) |
| 0x33C | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x340 | `DIVS R2, R0, R1` | `7E402000` |  |
| 0x344 | `MOVF R4` | `0C800000` |  |
| 0x348 | `STOR R2, R5` | `824A0000` |  |
| 0x34C | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x350 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x354 | `MOV R3, #0x10` | `00600010` |  |
| 0x358 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x35C | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x360 | `MOV R0, #0x0` | `00000000` | MOV32 R0, #0x80000000 (low half) |
| 0x364 | `MOVT R0, #0x8000` | `02008000` | MOV32 R0 (high half) |
| 0x368 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x36C | `DIVS R2, R0, #0x-1` | `3E40FFFF` |  |
| 0x370 | `MOVF R4` | `0C800000` |  |
| 0x374 | `STOR R2, R5` | `824A0000` |  |
| 0x378 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x37C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x380 | `MOV R3, #0x11` | `00600011` |  |
| 0x384 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x388 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x38C | `MOV R0, #0x0` | `00000000` | MOV32 R0, #0x0 (low half) |
| 0x390 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x394 | `MOV R1, #0x5` | `00200005` | MOV32 R1, #0x5 (low half) |
| 0x398 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x39C | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x3A0 | `DIVS R2, R0, R1` | `7E402000` |  |
| 0x3A4 | `MOVF R4` | `0C800000` |  |
| 0x3A8 | `STOR R2, R5` | `824A0000` |  |
| 0x3AC | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x3B0 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x3B4 | `MOV R3, #0x12` | `00600012` |  |
| 0x3B8 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x3BC | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x3C0 | `MOV R0, #0xFFFA` | `0000FFFA` | MOV32 R0, #0xFFFFFFFA (low half) |
| 0x3C4 | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x3C8 | `MOV R3, #0x5` | `00600005` |  |
| 0x3CC | `CMP R3, #0x2` | `35C60002` | flags = 0010 (C: 5 >= 2) |
| 0x3D0 | `DIVS R2, R0, #0x3` | `3E400003` |  |
| 0x3D4 | `MOVF R4` | `0C800000` |  |
| 0x3D8 | `STOR R2, R5` | `824A0000` |  |
| 0x3DC | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x3E0 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x3E4 | `MOV R3, #0x13` | `00600013` |  |
| 0x3E8 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x3EC | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x3F0 | `MOV R0, #0x1` | `00000001` | MOV32 R0, #0x1 (low half) |
| 0x3F4 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x3F8 | `MOV R1, #0x0` | `00200000` | MOV32 R1, #0x80000000 (low half) |
| 0x3FC | `MOVT R1, #0x8000` | `02208000` | MOV32 R1 (high half) |
| 0x400 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x404 | `DIVS R2, R0, R1` | `7E402000` |  |
| 0x408 | `MOVF R4` | `0C800000` |  |
| 0x40C | `STOR R2, R5` | `824A0000` |  |
| 0x410 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x414 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x418 | `MOV R3, #0x14` | `00600014` |  |
| 0x41C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x420 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x424 | `MOV R0, #0x0` | `00000000` | MOV32 R0, #0x80000000 (low half) |
| 0x428 | `MOVT R0, #0x8000` | `02008000` | MOV32 R0 (high half) |
| 0x42C | `MOV R1, #0x1` | `00200001` | MOV32 R1, #0x1 (low half) |
| 0x430 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x434 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x438 | `DIVS R2, R0, R1` | `7E402000` |  |
| 0x43C | `MOVF R4` | `0C800000` |  |
| 0x440 | `STOR R2, R5` | `824A0000` |  |
| 0x444 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x448 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x44C | `MOV R3, #0x15` | `00600015` |  |
| 0x450 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x454 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x458 | `MOV R0, #0xFFFF` | `0000FFFF` | MOV32 R0, #0xFFFFFFFF (low half) |
| 0x45C | `MOVT R0, #0xFFFF` | `0200FFFF` | MOV32 R0 (high half) |
| 0x460 | `CMP R14, #0x1` | `35DC0001` | flags = 1000 (N, and C = 0 since 0 < 1) |
| 0x464 | `DIVS R2, R0, #0x-1` | `3E40FFFF` |  |
| 0x468 | `MOVF R4` | `0C800000` |  |
| 0x46C | `STOR R2, R5` | `824A0000` |  |
| 0x470 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x474 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x478 | `MOV R3, #0x16` | `00600016` |  |
| 0x47C | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x480 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x484 | `MOV R0, #0x2D` | `0000002D` | MOV32 R0, #0x2D (low half) |
| 0x488 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x48C | `MOV R1, #0x6` | `00200006` | MOV32 R1, #0x6 (low half) |
| 0x490 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x494 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x498 | `DIV R0, R0, R1` | `6E002000` |  |
| 0x49C | `MOV R2, R0` | `40400000` |  |
| 0x4A0 | `MOVF R4` | `0C800000` |  |
| 0x4A4 | `STOR R2, R5` | `824A0000` |  |
| 0x4A8 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x4AC | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x4B0 | `MOV R3, #0x17` | `00600017` |  |
| 0x4B4 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x4B8 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x4BC | `MOV R0, #0x2D` | `0000002D` | MOV32 R0, #0x2D (low half) |
| 0x4C0 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x4C4 | `MOV R1, #0x6` | `00200006` | MOV32 R1, #0x6 (low half) |
| 0x4C8 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x4CC | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x4D0 | `DIV R1, R0, R1` | `6E202000` |  |
| 0x4D4 | `MOV R2, R1` | `40420000` |  |
| 0x4D8 | `MOVF R4` | `0C800000` |  |
| 0x4DC | `STOR R2, R5` | `824A0000` |  |
| 0x4E0 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x4E4 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x4E8 | `MOV R3, #0x18` | `00600018` |  |
| 0x4EC | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x4F0 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x4F4 | `MOV R0, #0x123` | `00000123` | MOV32 R0, #0x123 (low half) |
| 0x4F8 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x4FC | `MOV R1, #0x10` | `00200010` | MOV32 R1, #0x10 (low half) |
| 0x500 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x504 | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x508 | `MOV R12, R0` | `41800000` | R12 holds the dividend |
| 0x50C | `DIV R2, R12, R1` | `6E582000` |  |
| 0x510 | `MOVF R4` | `0C800000` |  |
| 0x514 | `STOR R2, R5` | `824A0000` |  |
| 0x518 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x51C | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x520 | `MOV R3, #0x19` | `00600019` |  |
| 0x524 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x528 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x52C | `MOV R0, #0x32` | `00000032` | MOV32 R0, #0x32 (low half) |
| 0x530 | `MOVT R0, #0x0` | `02000000` | MOV32 R0 (high half) |
| 0x534 | `MOV R1, #0x7` | `00200007` | MOV32 R1, #0x7 (low half) |
| 0x538 | `MOVT R1, #0x0` | `02200000` | MOV32 R1 (high half) |
| 0x53C | `SAVF R14` | `1DC00000` | flags = 0000 |
| 0x540 | `DIV R2, R0, R1` | `6E402000` |  |
| 0x544 | `B after_poison_26` | `C0000008` |  |
| 0x548 | `MOV R2, #0xBAD` | `00400BAD` | poison: must never execute |
| 0x54C | `MOVF R4` | `0C800000` | after_poison_26: |
| 0x550 | `STOR R2, R5` | `824A0000` |  |
| 0x554 | `STOR R12, R5, #0x4` | `838A0004` |  |
| 0x558 | `STOR R4, R5, #0x8` | `828A0008` |  |
| 0x55C | `MOV R3, #0x1A` | `0060001A` |  |
| 0x560 | `STOR R3, R5, #0xC` | `826A000C` |  |
| 0x564 | `ADD R5, R5, #0x10` | `22AA0010` |  |
| 0x568 | `HALT` | `D0000000` |  |
