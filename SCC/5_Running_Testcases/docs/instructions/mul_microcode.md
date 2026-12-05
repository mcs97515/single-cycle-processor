# mul_microcode.asm (microcode ROM: multiply and divide)

[All programs](README.md)

Source: [mul_microcode.mem](../../testbenches/mul_microcode.mem), [mul_microcode.lst](../../testbenches/mul_microcode.lst), [mul_microcode.asm](../../microcode/mul_microcode.asm)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x0 | `B mul_entry` | `C0000020` | 0x00 vector: MUL  Rd, Rs, Rt |
| 0x4 | `B mul_entry` | `C000001C` | 0x04 vector: MUL  Rd, Rs, #imm |
| 0x8 | `B muls_entry` | `C0000020` | 0x08 vector: MULS Rd, Rs, Rt |
| 0xC | `B muls_entry` | `C000001C` | 0x0C vector: MULS Rd, Rs, #imm |
| 0x10 | `B div_entry` | `C00000C8` | 0x10 vector: DIV  Rd, Rs, Rt |
| 0x14 | `B div_entry` | `C00000C4` | 0x14 vector: DIV  Rd, Rs, #imm |
| 0x18 | `B divs_entry` | `C00000C8` | 0x18 vector: DIVS Rd, Rs, Rt |
| 0x1C | `B divs_entry` | `C00000C4` | 0x1C vector: DIVS Rd, Rs, #imm |
| 0x20 | `MOV R11, #0x0` | `01600000` | mul_entry: no flags wanted |
| 0x24 | `B core` | `C0000008` |  |
| 0x28 | `MOV R11, #0x1` | `01600001` | muls_entry: MULS: compute and publish flags after the loop |
| 0x2C | `MOV R6, R0` | `40C00000` | core: keep the original A and B for the MULS V flag |
| 0x30 | `MOV R7, R1` | `40E20000` |  |
| 0x34 | `MOV R2, #0x0` | `00400000` | product = 0 |
| 0x38 | `MOV R3, #0x0` | `00600000` |  |
| 0x3C | `MOV R4, #0x0` | `00800000` | mcand high word = 0 |
| 0x40 | `CMP R1, #0x0` | `35C20000` | loop: stop once the multiplier has no 1 bits left |
| 0x44 | `B.EQ product_done` | `C2000034` |  |
| 0x48 | `ANDS R9, R1, #0x1` | `37220001` | test the multiplier's low bit |
| 0x4C | `B.EQ no_add` | `C2000014` |  |
| 0x50 | `ADDS R2, R2, R0` | `72440000` | product += mcand (low word, sets carry) |
| 0x54 | `B.LO no_carry` | `C2600008` |  |
| 0x58 | `ADD R3, R3, #0x1` | `22660001` | carry into the high word |
| 0x5C | `ADD R3, R3, R4` | `62668000` | no_carry: high word += mcand high |
| 0x60 | `LSR R9, R0, #0x1F` | `0B20001F` | no_add: mcand <<= 1 across both words: |
| 0x64 | `LSL R4, R4, #0x1` | `08880001` | high = (high << 1) \| (low >> 31) |
| 0x68 | `OR R4, R4, R9` | `68892000` |  |
| 0x6C | `LSL R0, R0, #0x1` | `08000001` | low  = low << 1 |
| 0x70 | `LSR R1, R1, #0x1` | `0A220001` | mplier >>= 1 |
| 0x74 | `B loop` | `C000FFCC` |  |
| 0x78 | `MOV R12, R3` | `41860000` | product_done: signed high = high ... |
| 0x7C | `CMP R6, #0x0` | `35CC0000` |  |
| 0x80 | `B.PL a_pos` | `C2A00008` |  |
| 0x84 | `SUB R12, R12, R7` | `6598E000` | ... - B   when A < 0 |
| 0x88 | `CMP R7, #0x0` | `35CE0000` | a_pos: |
| 0x8C | `B.PL b_pos` | `C2A00008` |  |
| 0x90 | `SUB R12, R12, R6` | `6598C000` | ... - A   when B < 0 |
| 0x94 | `CMP R11, #0x0` | `35D60000` | b_pos: plain MUL: done, flags untouched |
| 0x98 | `B.EQ finish` | `C2000038` |  |
| 0x9C | `LSR R10, R2, #0x1F` | `0B44001F` | N = low[31] |
| 0xA0 | `LSL R9, R10, #0x3` | `09340003` | R9 = flag word, bits N=3 Z=2 C=1 V=0 |
| 0xA4 | `CMP R2, #0x0` | `35C40000` | Z = (low == 0) |
| 0xA8 | `B.NE z_done` | `C2200008` |  |
| 0xAC | `OR R9, R9, #0x4` | `29320004` |  |
| 0xB0 | `CMP R12, #0x0` | `35D80000` | z_done: C = (signed high != 0) |
| 0xB4 | `B.EQ c_done` | `C2000008` |  |
| 0xB8 | `OR R9, R9, #0x2` | `29320002` |  |
| 0xBC | `SUB R13, R14, R10` | `65BD4000` | c_done: R13 = 0 - low[31] = sign-extension of low (0 or -1) |
| 0xC0 | `CMP R12, R13` | `75D9A000` | V = (signed high != sign-extension of low) |
| 0xC4 | `B.EQ v_done` | `C2000008` |  |
| 0xC8 | `OR R9, R9, #0x1` | `29320001` |  |
| 0xCC | `SAVF R9` | `1D200000` | v_done: publish NZCV to the program's flags |
| 0xD0 | `MOV R3, R12` | `40780000` | finish: return the signed high word |
| 0xD4 | `HALT` | `D0000000` | micro-return: handler commits R2 -> Rd, R3 -> R12 |
| 0xD8 | `MOV R11, #0x0` | `01600000` | div_entry: no flags wanted |
| 0xDC | `B div_core` | `C0000008` |  |
| 0xE0 | `MOV R11, #0x1` | `01600001` | divs_entry: DIVS: compute and publish flags after the loop |
| 0xE4 | `MOV R6, R0` | `40C00000` | div_core: keep the original A and B for the signs |
| 0xE8 | `MOV R7, R1` | `40E20000` |  |
| 0xEC | `MOV R4, R0` | `40800000` | R4 = \|A\| |
| 0xF0 | `CMP R6, #0x0` | `35CC0000` |  |
| 0xF4 | `B.PL div_a_pos` | `C2A00008` |  |
| 0xF8 | `SUB R4, R14, R6` | `649CC000` |  |
| 0xFC | `MOV R5, R1` | `40A20000` | div_a_pos: R5 = \|B\| |
| 0x100 | `CMP R7, #0x0` | `35CE0000` |  |
| 0x104 | `B.PL div_b_pos` | `C2A00008` |  |
| 0x108 | `SUB R5, R14, R7` | `64BCE000` |  |
| 0x10C | `MOV R2, #0x0` | `00400000` | div_b_pos: quotient = 0 |
| 0x110 | `MOV R3, #0x0` | `00600000` | remainder = 0 |
| 0x114 | `MOV R8, #0x20` | `01000020` | 32 steps |
| 0x118 | `LSR R9, R4, #0x1F` | `0B28001F` | div_loop: remainder = (remainder << 1) \| top bit of \|A\| |
| 0x11C | `LSL R3, R3, #0x1` | `08660001` |  |
| 0x120 | `OR R3, R3, R9` | `68672000` |  |
| 0x124 | `LSL R4, R4, #0x1` | `08880001` |  |
| 0x128 | `LSL R2, R2, #0x1` | `08440001` | quotient <<= 1 |
| 0x12C | `CMP R3, R5` | `75C6A000` | LO: remainder < \|B\| (unsigned), no subtract |
| 0x130 | `B.LO div_next` | `C260000C` |  |
| 0x134 | `SUB R3, R3, R5` | `6466A000` |  |
| 0x138 | `OR R2, R2, #0x1` | `28440001` |  |
| 0x13C | `SUBS R8, R8, #0x1` | `35100001` | div_next: |
| 0x140 | `B.NE div_loop` | `C220FFD8` |  |
| 0x144 | `CMP R6, #0x0` | `35CC0000` | remainder takes the sign of A |
| 0x148 | `B.PL div_r_done` | `C2A00008` |  |
| 0x14C | `SUB R3, R14, R3` | `647C6000` |  |
| 0x150 | `XORS R9, R6, R7` | `7B2CE000` | div_r_done: MI: the signs of A and B differ |
| 0x154 | `B.PL div_q_done` | `C2A00008` |  |
| 0x158 | `SUB R2, R14, R2` | `645C4000` |  |
| 0x15C | `CMP R11, #0x0` | `35D60000` | div_q_done: plain DIV: done, flags untouched |
| 0x160 | `B.EQ div_finish` | `C2000030` |  |
| 0x164 | `LSR R10, R2, #0x1F` | `0B44001F` | N = quotient[31] |
| 0x168 | `LSL R9, R10, #0x3` | `09340003` | R9 = flag word, bits N=3 Z=2 C=1 V=0 (C stays 0) |
| 0x16C | `CMP R2, #0x0` | `35C40000` | Z = (quotient == 0) |
| 0x170 | `B.NE div_z_done` | `C2200008` |  |
| 0x174 | `OR R9, R9, #0x4` | `29320004` |  |
| 0x178 | `XORS R10, R6, R7` | `7B4CE000` | div_z_done: V only when the signs match ... |
| 0x17C | `B.MI div_v_done` | `C2800010` |  |
| 0x180 | `CMP R2, #0x0` | `35C40000` | ... and the quotient is negative |
| 0x184 | `B.PL div_v_done` | `C2A00008` |  |
| 0x188 | `OR R9, R9, #0x1` | `29320001` |  |
| 0x18C | `SAVF R9` | `1D200000` | div_v_done: publish NZCV to the program's flags |
| 0x190 | `HALT` | `D0000000` | div_finish: micro-return: handler commits R2 -> Rd, R3 -> R12 |
