# cp5_stack.asm (cp5_stack_tb)

[All programs](README.md)

Source: [cp5_stack.asm](../../testbenches/cp5_stack.asm), [cp5_stack.mem](../../testbenches/cp5_stack.mem), [cp5_stack.lst](../../testbenches/cp5_stack.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x0 | `MOV R5, #0x800` | `00A00800` | result pointer |
| 0x4 | `STOR R13, R5` | `83AA0000` | 0x0000FFC0  R13 starts at the stack base |
| 0x8 | `MOVF R4` | `0C800000` |  |
| 0xC | `STOR R4, R5, #0x4` | `828A0004` | 0x00000000  S = 0 |
| 0x10 | `MOV R0, #0x11` | `00000011` |  |
| 0x14 | `MOV R1, #0x22` | `00200022` |  |
| 0x18 | `MOV R2, #0x33` | `00400033` |  |
| 0x1C | `CMP R14, #0x1` | `35DC0001` | flags = 1000 |
| 0x20 | `PUSH R0` | `42000000` |  |
| 0x24 | `PUSH R1` | `42200000` |  |
| 0x28 | `PUSH R2` | `42400000` |  |
| 0x2C | `MOVF R4` | `0C800000` |  |
| 0x30 | `STOR R4, R5, #0x8` | `828A0008` | 0x00000008  NZCV unchanged, S = 0 |
| 0x34 | `STOR R13, R5, #0xC` | `83AA000C` | 0x0000FFCC  three words pushed |
| 0x38 | `MOV R6, #0xFFC0` | `00C0FFC0` |  |
| 0x3C | `LOAD R3, R6` | `806C0000` |  |
| 0x40 | `STOR R3, R5, #0x10` | `826A0010` | 0x00000011  first push at the base |
| 0x44 | `LOAD R3, R6, #0x8` | `806C0008` |  |
| 0x48 | `STOR R3, R5, #0x14` | `826A0014` | 0x00000033  third push at base + 8 |
| 0x4C | `POP R7` | `44E00000` |  |
| 0x50 | `POP R8` | `45000000` |  |
| 0x54 | `POP R9` | `45200000` |  |
| 0x58 | `STOR R7, R5, #0x18` | `82EA0018` | 0x00000033 |
| 0x5C | `STOR R8, R5, #0x1C` | `830A001C` | 0x00000022 |
| 0x60 | `STOR R9, R5, #0x20` | `832A0020` | 0x00000011 |
| 0x64 | `STOR R13, R5, #0x24` | `83AA0024` | 0x0000FFC0  back to empty |
| 0x68 | `MOV R7, #0x7777` | `00E07777` |  |
| 0x6C | `POP R7` | `44E00000` |  |
| 0x70 | `STOR R7, R5, #0x28` | `82EA0028` | 0x00000000 |
| 0x74 | `STOR R13, R5, #0x2C` | `83AA002C` | 0x0000FFC0 |
| 0x78 | `MOVF R4` | `0C800000` |  |
| 0x7C | `STOR R4, R5, #0x30` | `828A0030` | 0x00000008  NZCV still from the CMP |
| 0x80 | `MOV R0, #0x100` | `00000100` | values 0x100, 0x101, ... |
| 0x84 | `MOV R1, #0xF` | `0020000F` |  |
| 0x88 | `PUSH R0` | `42000000` | fill: |
| 0x8C | `ADD R0, R0, #0x1` | `22000001` |  |
| 0x90 | `SUBS R1, R1, #0x1` | `34220001` |  |
| 0x94 | `B.NE fill` | `C220FFF4` |  |
| 0x98 | `MOVF R4` | `0C800000` |  |
| 0x9C | `STOR R4, R5, #0x34` | `828A0034` | 0x00000006  15 pushed: S = 0 (Z, C from the SUBS) |
| 0xA0 | `PUSH R0` | `42000000` | 16th push: 0x10F |
| 0xA4 | `MOVF R4` | `0C800000` |  |
| 0xA8 | `STOR R4, R5, #0x38` | `828A0038` | 0x00000016  S = 1 |
| 0xAC | `STOR R13, R5, #0x3C` | `83AA003C` | 0x00010000  full |
| 0xB0 | `MOV R0, #0xAAAA` | `0000AAAA` |  |
| 0xB4 | `PUSH R0` | `42000000` |  |
| 0xB8 | `STOR R13, R5, #0x40` | `83AA0040` | 0x00010000 |
| 0xBC | `MOV R6, #0xFFFC` | `00C0FFFC` |  |
| 0xC0 | `LOAD R3, R6` | `806C0000` |  |
| 0xC4 | `STOR R3, R5, #0x44` | `826A0044` | 0x0000AAAA  top word replaced |
| 0xC8 | `MOVF R4` | `0C800000` |  |
| 0xCC | `STOR R4, R5, #0x48` | `828A0048` | 0x00000016  S still 1 |
| 0xD0 | `POP R7` | `44E00000` |  |
| 0xD4 | `STOR R7, R5, #0x4C` | `82EA004C` | 0x0000AAAA |
| 0xD8 | `STOR R13, R5, #0x50` | `83AA0050` | 0x0000FFFC |
| 0xDC | `MOVF R4` | `0C800000` |  |
| 0xE0 | `STOR R4, R5, #0x54` | `828A0054` | 0x00000006  S = 0 |
| 0xE4 | `CLR R2` | `04400000` |  |
| 0xE8 | `MOV R1, #0xF` | `0020000F` |  |
| 0xEC | `POP R7` | `44E00000` | drain: |
| 0xF0 | `ADD R2, R2, R7` | `6244E000` |  |
| 0xF4 | `SUBS R1, R1, #0x1` | `34220001` |  |
| 0xF8 | `B.NE drain` | `C220FFF4` |  |
| 0xFC | `STOR R2, R5, #0x58` | `824A0058` | 0x00000F69  0x100 + ... + 0x10E |
| 0x100 | `STOR R13, R5, #0x5C` | `83AA005C` | 0x0000FFC0  empty again |
| 0x104 | `MOV R0, #0x1F` | `0000001F` |  |
| 0x108 | `SAVF R0` | `1C000000` |  |
| 0x10C | `MOVF R4` | `0C800000` |  |
| 0x110 | `STOR R4, R5, #0x60` | `828A0060` | 0x0000001F  S and NZCV all set |
| 0x114 | `MOV R0, #0x10` | `00000010` |  |
| 0x118 | `SAVF R0` | `1C000000` | S = 1, NZCV = 0000 |
| 0x11C | `MOV R1, #0x3` | `00200003` |  |
| 0x120 | `MOV R2, #0x4` | `00400004` |  |
| 0x124 | `MULS R3, R1, R2` | `70624000` |  |
| 0x128 | `MOVF R4` | `0C800000` |  |
| 0x12C | `STOR R4, R5, #0x64` | `828A0064` | 0x00000010  S kept by MULS |
| 0x130 | `DIVS R3, R2, R1` | `7E642000` |  |
| 0x134 | `MOVF R4` | `0C800000` |  |
| 0x138 | `STOR R4, R5, #0x68` | `828A0068` | 0x00000010  S kept by DIVS |
| 0x13C | `SAVF R14` | `1DC00000` |  |
| 0x140 | `MOVF R4` | `0C800000` |  |
| 0x144 | `STOR R4, R5, #0x6C` | `828A006C` | 0x00000000  SAVF clears S |
| 0x148 | `PUSH R13` | `43A00000` |  |
| 0x14C | `STOR R13, R5, #0x70` | `83AA0070` | 0x0000FFC4 |
| 0x150 | `MOV R6, #0xFFC0` | `00C0FFC0` |  |
| 0x154 | `LOAD R3, R6` | `806C0000` |  |
| 0x158 | `STOR R3, R5, #0x74` | `826A0074` | 0x0000FFC0  the value pushed |
| 0x15C | `POP R13` | `45A00000` |  |
| 0x160 | `STOR R13, R5, #0x78` | `83AA0078` | 0x0000FFC0 |
| 0x164 | `HALT` | `D0000000` |  |
