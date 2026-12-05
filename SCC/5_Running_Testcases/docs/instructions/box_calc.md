# box_calc.asm (box_calc_tb) - Group 3 CP5 testcase

[All programs](README.md)

Source: [box_calc.asm](../../group3_testcase/box_calc.asm), [box_calc.mem](../../testbenches/box_calc.mem), [box_calc.lst](../../testbenches/box_calc.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x1000 | `FCB #0x6` | `00000006` | N: number of boxes |
| 0x1004 | `FCB #0x2` | `00000002` | box 0: L |
| 0x1008 | `FCB #0x3` | `00000003` | box 0: W |
| 0x100C | `FCB #0x4` | `00000004` | box 0: H |
| 0x1010 | `FCB #0x5` | `00000005` | box 1: L |
| 0x1014 | `FCB #0x5` | `00000005` | box 1: W |
| 0x1018 | `FCB #0x5` | `00000005` | box 1: H |
| 0x101C | `FCB #0xA` | `0000000A` | box 2: L |
| 0x1020 | `FCB #0x1` | `00000001` | box 2: W |
| 0x1024 | `FCB #0x7` | `00000007` | box 2: H |
| 0x1028 | `FCB #0x3E8` | `000003E8` | box 3: L |
| 0x102C | `FCB #0x3E8` | `000003E8` | box 3: W |
| 0x1030 | `FCB #0x3` | `00000003` | box 3: H |
| 0x1034 | `FCB #0x7D0` | `000007D0` | box 4: L |
| 0x1038 | `FCB #0x7D0` | `000007D0` | box 4: W |
| 0x103C | `FCB #0x258` | `00000258` | box 4: H |
| 0x1040 | `FCB #0xBB8` | `00000BB8` | box 5: L |
| 0x1044 | `FCB #0xBB8` | `00000BB8` | box 5: W |
| 0x1048 | `FCB #0xFA` | `000000FA` | box 5: H |
| 0x1100 | `FCB #0x18` | `00000018` | box 0: volume |
| 0x1104 | `FCB #0x34` | `00000034` | box 0: area |
| 0x1108 | `FCB #0x48` | `00000048` | box 0: weight |
| 0x110C | `FCB #0x0` | `00000000` | box 0: status |
| 0x1110 | `FCB #0x7D` | `0000007D` | box 1: volume |
| 0x1114 | `FCB #0x96` | `00000096` | box 1: area |
| 0x1118 | `FCB #0x177` | `00000177` | box 1: weight |
| 0x111C | `FCB #0x1` | `00000001` | box 1: status |
| 0x1120 | `FCB #0x46` | `00000046` | box 2: volume |
| 0x1124 | `FCB #0xAE` | `000000AE` | box 2: area |
| 0x1128 | `FCB #0xD2` | `000000D2` | box 2: weight |
| 0x112C | `FCB #0x0` | `00000000` | box 2: status |
| 0x1130 | `FCB #0x2DC6C0` | `002DC6C0` | box 3: volume |
| 0x1134 | `FCB #0x1EB360` | `001EB360` | box 3: area |
| 0x1138 | `FCB #0x895440` | `00895440` | box 3: weight |
| 0x113C | `FCB #0x4` | `00000004` | box 3: status |
| 0x1140 | `FCB #0x8F0D1800` | `8F0D1800` | box 4: volume |
| 0x1144 | `FCB #0xC35000` | `00C35000` | box 4: area |
| 0x1148 | `FCB #0xAD274800` | `AD274800` | box 4: weight |
| 0x114C | `FCB #0xE` | `0000000E` | box 4: status |
| 0x1150 | `FCB #0x861C4680` | `861C4680` | box 5: volume |
| 0x1154 | `FCB #0x1406F40` | `01406F40` | box 5: area |
| 0x1158 | `FCB #0x9254D380` | `9254D380` | box 5: weight |
| 0x115C | `FCB #0xE` | `0000000E` | box 5: status |
| 0x1340 | `FCB #0x8F0D1800` | `8F0D1800` | largest volume |
| 0x1344 | `FCB #0x4` | `00000004` | box with largest volume |
| 0x1348 | `FCB #0x18` | `00000018` | smallest volume |
| 0x134C | `FCB #0x0` | `00000000` | box with smallest volume |
| 0x1350 | `FCB #0x1557261B` | `1557261B` | total volume (low 32 bits) |
| 0x1354 | `FCB #0x1` | `00000001` | carries out of the total |
| 0x1358 | `FCB #0x3` | `00000003` | boxes with area > 1000 |
| 0x135C | `FCB #0x3` | `00000003` | boxes with volume > 1,000,000 |
| 0x1360 | `FCB #0x375BDA67` | `375BDA67` | checksum |
| 0x0 | `MOV R0, #0x1004` | `00001004` | setup: box pointer |
| 0x4 | `MOV R1, #0x1300` | `00201300` | summary base |
| 0x8 | `MOV R2, #0x1200` | `00401200` | result pointer (expected results are 0x100 below) |
| 0xC | `LOAD R11, R0, #0x-4` | `8160FFFC` | N |
| 0x10 | `SUB R11, R11, #0x1` | `25760001` | boxes left after this one (loop ends below 0) |
| 0x14 | `STOR R14, R1` | `83C20000` | largest volume = 0 |
| 0x18 | `STOR R14, R1, #0x4` | `83C20004` |  |
| 0x1C | `SET R6` | `06C00000` | smallest volume starts at 0xFFFFFFFF |
| 0x20 | `STOR R6, R1, #0x8` | `82C20008` |  |
| 0x24 | `STOR R14, R1, #0xC` | `83C2000C` |  |
| 0x28 | `STOR R14, R1, #0x10` | `83C20010` | total volume |
| 0x2C | `STOR R14, R1, #0x14` | `83C20014` | carries |
| 0x30 | `STOR R14, R1, #0x18` | `83C20018` | area > 1000 count |
| 0x34 | `STOR R14, R1, #0x1C` | `83C2001C` | volume > 1,000,000 count |
| 0x38 | `STOR R14, R1, #0x20` | `83C20020` | checksum |
| 0x3C | `STOR R14, R1, #0x24` | `83C20024` | mismatch count |
| 0x40 | `STOR R14, R1, #0x28` | `83C20028` | final status |
| 0x44 | `LOAD R3, R0` | `80600000` | box: L |
| 0x48 | `LOAD R4, R0, #0x4` | `80800004` | W |
| 0x4C | `LOAD R5, R0, #0x8` | `80A00008` | H |
| 0x50 | `CLR R10` | `05400000` | status |
| 0x54 | `MUL R6, R3, R4` | `60C68000` | L*W |
| 0x58 | `MUL R7, R6, R5` | `60ECA000` | volume = L*W*H |
| 0x5C | `MUL R9, R3, R5` | `6126A000` | L*H |
| 0x60 | `ADD R8, R6, R9` | `630D2000` |  |
| 0x64 | `MUL R9, R4, R5` | `6128A000` | W*H |
| 0x68 | `ADD R8, R8, R9` | `63112000` |  |
| 0x6C | `LSL R8, R8, #0x1` | `09100001` | area = 2*(L*W + L*H + W*H) |
| 0x70 | `MULS R9, R7, #0x3` | `312E0003` |  |
| 0x74 | `MOVF R6` | `0CC00000` | R6 bit 0 = V from the MULS |
| 0x78 | `CMP R3, R4` | `75C68000` |  |
| 0x7C | `B.NE notcube` | `C2200010` |  |
| 0x80 | `CMP R4, R5` | `75C8A000` |  |
| 0x84 | `B.NE notcube` | `C2200008` |  |
| 0x88 | `ORS R10, R10, #0x1` | `39540001` | bit 0: cube |
| 0x8C | `SAVF R6` | `1CC00000` | notcube: put the MULS flags back |
| 0x90 | `B.VC noovf` | `C2E00008` |  |
| 0x94 | `ORS R10, R10, #0x2` | `39540002` | bit 1: the weight overflowed (signed) |
| 0x98 | `CMP R8, #0x3E8` | `35D003E8` | noovf: |
| 0x9C | `B.LE smallarea` | `C3A00014` |  |
| 0xA0 | `ORS R10, R10, #0x4` | `39540004` | bit 2: large area |
| 0xA4 | `LOAD R6, R1, #0x18` | `80C20018` |  |
| 0xA8 | `ADD R6, R6, #0x1` | `22CC0001` |  |
| 0xAC | `STOR R6, R1, #0x18` | `82C20018` |  |
| 0xB0 | `MOV R6, #0x0` | `00C00000` | smallarea: |
| 0xB4 | `MOVT R6, #0x8000` | `02C08000` | R6 = 0x80000000 |
| 0xB8 | `ANDS R6, R7, R6` | `76CEC000` |  |
| 0xBC | `B.EQ #0xC` | `C200000C` |  |
| 0xC0 | `ORS R10, R10, #0x8` | `39540008` | bit 3: volume >= 2^31 |
| 0xC4 | `MOV R6, #0x4240` | `00C04240` | lowvol: MOV32 R6, #0xF4240 (low half) |
| 0xC8 | `MOVT R6, #0xF` | `02C0000F` | MOV32 R6 (high half) |
| 0xCC | `CMP R7, R6` | `75CEC000` |  |
| 0xD0 | `B.HI bigbox` | `C3000008` |  |
| 0xD4 | `B notbig` | `C0000010` |  |
| 0xD8 | `LOAD R6, R1, #0x1C` | `80C2001C` | bigbox: |
| 0xDC | `ADD R6, R6, #0x1` | `22CC0001` |  |
| 0xE0 | `STOR R6, R1, #0x1C` | `82C2001C` |  |
| 0xE4 | `LOAD R6, R1` | `80C20000` | notbig: |
| 0xE8 | `CMP R7, R6` | `75CEC000` |  |
| 0xEC | `B.LS notmax` | `C3200014` |  |
| 0xF0 | `STOR R7, R1` | `82E20000` |  |
| 0xF4 | `SUB R6, R2, #0x1200` | `24C41200` | box number = (result pointer - 0x1200) / 16 |
| 0xF8 | `LSR R6, R6, #0x4` | `0ACC0004` |  |
| 0xFC | `STOR R6, R1, #0x4` | `82C20004` |  |
| 0x100 | `LOAD R6, R1, #0x8` | `80C20008` | notmax: |
| 0x104 | `CMP R7, R6` | `75CEC000` |  |
| 0x108 | `B.HS notmin` | `C2400014` |  |
| 0x10C | `STOR R7, R1, #0x8` | `82E20008` |  |
| 0x110 | `SUB R6, R2, #0x1200` | `24C41200` | box number |
| 0x114 | `LSR R6, R6, #0x4` | `0ACC0004` |  |
| 0x118 | `STOR R6, R1, #0xC` | `82C2000C` |  |
| 0x11C | `LOAD R6, R1, #0x10` | `80C20010` | notmin: |
| 0x120 | `ADDS R6, R6, R7` | `72CCE000` |  |
| 0x124 | `STOR R6, R1, #0x10` | `82C20010` |  |
| 0x128 | `B.LO nocarry` | `C2600010` |  |
| 0x12C | `LOAD R6, R1, #0x14` | `80C20014` |  |
| 0x130 | `ADD R6, R6, #0x1` | `22CC0001` |  |
| 0x134 | `STOR R6, R1, #0x14` | `82C20014` |  |
| 0x138 | `MUL R6, R3, R4` | `60C68000` | nocarry: L*W |
| 0x13C | `CLR R3` | `04600000` | running sum |
| 0x140 | `ADD R3, R3, R6` | `6266C000` | addlw: |
| 0x144 | `SUBS R5, R5, #0x1` | `34AA0001` |  |
| 0x148 | `B.GT addlw` | `C380FFF8` | signed: more layers left |
| 0x14C | `CMP R3, R7` | `75C6E000` |  |
| 0x150 | `B.EQ volok` | `C2000008` |  |
| 0x154 | `ORS R10, R10, #0x10` | `39540010` | bit 4: the two volume methods disagree |
| 0x158 | `STOR R7, R2` | `82E40000` | volok: |
| 0x15C | `STOR R8, R2, #0x4` | `83040004` |  |
| 0x160 | `STOR R9, R2, #0x8` | `83240008` |  |
| 0x164 | `STOR R10, R2, #0xC` | `8344000C` |  |
| 0x168 | `LOAD R6, R1, #0x20` | `80C20020` |  |
| 0x16C | `XORS R6, R6, R7` | `7ACCE000` |  |
| 0x170 | `XORS R6, R6, R8` | `7ACD0000` |  |
| 0x174 | `XORS R6, R6, R9` | `7ACD2000` |  |
| 0x178 | `XORS R6, R6, R10` | `7ACD4000` |  |
| 0x17C | `STOR R6, R1, #0x20` | `82C20020` |  |
| 0x180 | `LOAD R3, R2, #0x-100` | `8064FF00` | expected volume |
| 0x184 | `XOR R3, R3, R7` | `6A66E000` |  |
| 0x188 | `LOAD R4, R2, #0x-FC` | `8084FF04` | expected area |
| 0x18C | `XOR R4, R4, R8` | `6A890000` |  |
| 0x190 | `ORS R3, R3, R4` | `78668000` |  |
| 0x194 | `LOAD R4, R2, #0x-F8` | `8084FF08` | expected weight |
| 0x198 | `XOR R4, R4, R9` | `6A892000` |  |
| 0x19C | `ORS R3, R3, R4` | `78668000` |  |
| 0x1A0 | `LOAD R4, R2, #0x-F4` | `8084FF0C` | expected status |
| 0x1A4 | `XOR R4, R4, R10` | `6A894000` |  |
| 0x1A8 | `ORS R3, R3, R4` | `78668000` |  |
| 0x1AC | `B.EQ boxok` | `C2000010` |  |
| 0x1B0 | `LOAD R4, R1, #0x24` | `80820024` |  |
| 0x1B4 | `ADD R4, R4, #0x1` | `22880001` |  |
| 0x1B8 | `STOR R4, R1, #0x24` | `82820024` |  |
| 0x1BC | `ADD R0, R0, #0xC` | `2200000C` | boxok: |
| 0x1C0 | `ADD R2, R2, #0x10` | `22440010` |  |
| 0x1C4 | `SUBS R11, R11, #0x1` | `35760001` |  |
| 0x1C8 | `B.PL box` | `C2A0FE7C` |  |
| 0x1CC | `MOV R0, #0x1300` | `00001300` |  |
| 0x1D0 | `MOV R2, #0x1340` | `00401340` |  |
| 0x1D4 | `MOV R5, #0x9` | `00A00009` |  |
| 0x1D8 | `LOAD R3, R0` | `80600000` | sumchk: |
| 0x1DC | `LOAD R4, R2` | `80840000` |  |
| 0x1E0 | `CMP R3, R4` | `75C68000` |  |
| 0x1E4 | `B.EQ sumok` | `C2000010` |  |
| 0x1E8 | `LOAD R4, R1, #0x24` | `80820024` |  |
| 0x1EC | `ADD R4, R4, #0x1` | `22880001` |  |
| 0x1F0 | `STOR R4, R1, #0x24` | `82820024` |  |
| 0x1F4 | `ADD R0, R0, #0x4` | `22000004` | sumok: |
| 0x1F8 | `ADD R2, R2, #0x4` | `22440004` |  |
| 0x1FC | `SUBS R5, R5, #0x1` | `34AA0001` |  |
| 0x200 | `B.NE sumchk` | `C220FFD8` |  |
| 0x204 | `LOAD R3, R1, #0x24` | `80620024` |  |
| 0x208 | `CMP R3, #0x0` | `35C60000` |  |
| 0x20C | `B.NE fail` | `C2200010` |  |
| 0x210 | `MOV R3, #0x600D` | `0060600D` |  |
| 0x214 | `STOR R3, R1, #0x28` | `82620028` |  |
| 0x218 | `HALT` | `D0000000` |  |
| 0x21C | `MOV R3, #0xBAD` | `00600BAD` | fail: |
| 0x220 | `STOR R3, R1, #0x28` | `82620028` |  |
| 0x224 | `HALT` | `D0000000` |  |
