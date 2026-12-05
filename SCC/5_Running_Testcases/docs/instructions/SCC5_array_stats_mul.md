# SCC5_array_stats_mul.asm (Group 4, CP4 program)

[All programs](README.md)

Source: [SCC5_array_stats_mul.asm](../../testbenches/SCC5_array_stats_mul.asm), [SCC5_array_stats_mul.mem](../../testbenches/SCC5_array_stats_mul.mem), [SCC5_array_stats_mul.lst](../../testbenches/SCC5_array_stats_mul.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0xD600 | `FCB #0x9` | `00000009` |  |
| 0xD604 | `FCB #0x2` | `00000002` |  |
| 0xD608 | `FCB #0x7` | `00000007` |  |
| 0xD60C | `FCB #0x4` | `00000004` |  |
| 0xD610 | `FCB #0x1` | `00000001` |  |
| 0xD614 | `FCB #0x8` | `00000008` |  |
| 0xD618 | `FCB #0x3` | `00000003` |  |
| 0xD61C | `FCB #0x6` | `00000006` |  |
| 0xD640 | `FCB #0x0` | `00000000` |  |
| 0xD644 | `FCB #0x0` | `00000000` |  |
| 0xD648 | `FCB #0x0` | `00000000` |  |
| 0xD64C | `FCB #0x0` | `00000000` |  |
| 0xD650 | `FCB #0x0` | `00000000` |  |
| 0x0 | `MOV R0, #0xD600` | `0000D600` | start: |
| 0x4 | `MOV R1, #0x8` | `00200008` |  |
| 0x8 | `CLR R2` | `04400000` |  |
| 0xC | `MOV R3, #0x7FFF` | `00607FFF` |  |
| 0x10 | `CLR R4` | `04800000` |  |
| 0x14 | `CLR R5` | `04A00000` |  |
| 0x18 | `CLR R6` | `04C00000` |  |
| 0x1C | `MOV R7, R0` | `40E00000` |  |
| 0x20 | `CLR R9` | `05200000` |  |
| 0x24 | `CMP R6, R1` | `75CC2000` | loop: |
| 0x28 | `B.EQ finished` | `C2000054` |  |
| 0x2C | `LOAD R8, R7` | `810E0000` |  |
| 0x30 | `ADD R2, R2, R8` | `62450000` |  |
| 0x34 | `CMP R8, R3` | `75D06000` |  |
| 0x38 | `B.MI update_min` | `C2800008` |  |
| 0x3C | `B min_done` | `C0000008` |  |
| 0x40 | `MOV R3, R8` | `40700000` | update_min: |
| 0x44 | `CMP R4, R8` | `75C90000` | min_done: |
| 0x48 | `B.MI update_max` | `C2800008` |  |
| 0x4C | `B max_done` | `C0000008` |  |
| 0x50 | `MOV R4, R8` | `40900000` | update_max: |
| 0x54 | `AND R10, R8, #0x1` | `27500001` | max_done: |
| 0x58 | `CMP R10, #0x0` | `35D40000` |  |
| 0x5C | `B.NE odd_value` | `C2200008` |  |
| 0x60 | `ADD R5, R5, #0x1` | `22AA0001` |  |
| 0x64 | `ADD R10, R6, #0x1` | `234C0001` | odd_value: |
| 0x68 | `MUL R10, R8, R10` | `61514000` |  |
| 0x6C | `ADD R9, R9, R10` | `63334000` |  |
| 0x70 | `ADD R7, R7, #0x4` | `22EE0004` |  |
| 0x74 | `ADD R6, R6, #0x1` | `22CC0001` |  |
| 0x78 | `B loop` | `C000FFAC` |  |
| 0x7C | `MOV R11, #0xD640` | `0160D640` | finished: |
| 0x80 | `STOR R2, R11` | `82560000` |  |
| 0x84 | `STOR R3, R11, #0x4` | `82760004` |  |
| 0x88 | `STOR R4, R11, #0x8` | `82960008` |  |
| 0x8C | `STOR R5, R11, #0xC` | `82B6000C` |  |
| 0x90 | `STOR R9, R11, #0x10` | `83360010` |  |
| 0x94 | `HALT` | `D0000000` |  |
