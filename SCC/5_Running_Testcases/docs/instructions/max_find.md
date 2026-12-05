# max_find.asm (max_find_tb)

[All programs](README.md)

Source: [max_find.asm](../../group3_testcase/max_find.asm), [max_find.mem](../../testbenches/max_find.mem), [max_find.lst](../../testbenches/max_find.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x400 | `FCB #0x17` | `00000017` | a[0] = 23 |
| 0x404 | `FCB #0xFFFFFFFB` | `FFFFFFFB` | a[1] = -5 |
| 0x408 | `FCB #0x2A` | `0000002A` | a[2] = 42 |
| 0x40C | `FCB #0x8` | `00000008` | a[3] = 8 |
| 0x410 | `FCB #0xFFFFFFE1` | `FFFFFFE1` | a[4] = -31 |
| 0x414 | `FCB #0x63` | `00000063` | a[5] = 99 |
| 0x418 | `FCB #0x0` | `00000000` | a[6] = 0 |
| 0x41C | `FCB #0xF` | `0000000F` | a[7] = 15 |
| 0x420 | `FCB #0xFFFFFFFE` | `FFFFFFFE` | a[8] = -2 |
| 0x424 | `FCB #0x3D` | `0000003D` | a[9] = 61 |
| 0x00 | `MOV R0, #0x400` | `00000400` | setup: pointer to the array |
| 0x04 | `MOV R1, #0xA` | `0020000A` | length |
| 0x08 | `LSL R2, R1, #0x2` | `08420002` | length * 4 bytes |
| 0x0C | `ADD R2, R0, R2` | `62404000` | end address (one past the last element) |
| 0x10 | `LOAD R3, R0` | `80600000` | max = a[0] |
| 0x14 | `MOV R4, R3` | `40860000` | min = a[0] |
| 0x18 | `MOV R5, R3` | `40A60000` | sum = a[0] |
| 0x1C | `CLR R6` | `04C00000` | index of max = 0 |
| 0x20 | `MOV R7, #0x1` | `00E00001` | i = 1 |
| 0x24 | `ADD R0, R0, #0x4` | `22000004` | point at a[1] |
| 0x28 | `CMP R0, R2` | `75C04000` | loop: |
| 0x2C | `B.EQ done` | `C2000034` | stop at the end of the array |
| 0x30 | `LOAD R8, R0` | `81000000` | R8 = a[i] |
| 0x34 | `ADD R5, R5, R8` | `62AB0000` | sum = sum + a[i] |
| 0x38 | `CMP R8, R3` | `75D06000` |  |
| 0x3C | `B.LE notmax` | `C3A0000C` | signed: a[i] <= max, keep the max |
| 0x40 | `MOV R3, R8` | `40700000` | new max |
| 0x44 | `MOV R6, R7` | `40CE0000` | and where it was found |
| 0x48 | `CMP R8, R4` | `75D08000` | notmax: |
| 0x4C | `B.GE notmin` | `C3400008` | signed: a[i] >= min, keep the min |
| 0x50 | `MOV R4, R8` | `40900000` | new min |
| 0x54 | `ADD R0, R0, #0x4` | `22000004` | notmin: next element |
| 0x58 | `ADD R7, R7, #0x1` | `22EE0001` | i = i + 1 |
| 0x5C | `B loop` | `C000FFCC` |  |
| 0x60 | `MOV R9, #0x800` | `01200800` | done: results base |
| 0x64 | `STOR R3, R9` | `82720000` | max |
| 0x68 | `STOR R6, R9, #0x4` | `82D20004` | index of max |
| 0x6C | `STOR R4, R9, #0x8` | `82920008` | min |
| 0x70 | `STOR R5, R9, #0xC` | `82B2000C` | sum |
| 0x74 | `HALT` | `D0000000` |  |
