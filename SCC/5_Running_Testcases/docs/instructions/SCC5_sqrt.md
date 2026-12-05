# SCC5_sqrt.asm (Group 1, CP4 program)

[All programs](README.md)

Source: [SCC5_sqrt.asm](../../testbenches/SCC5_sqrt.asm), [SCC5_sqrt.mem](../../testbenches/SCC5_sqrt.mem), [SCC5_sqrt.lst](../../testbenches/SCC5_sqrt.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x400 | `FCB #0x0` | `00000000` | [0x400] 0          -> root 0 |
| 0x404 | `FCB #0x1` | `00000001` | [0x404] 1          -> root 1 |
| 0x408 | `FCB #0x2` | `00000002` | [0x408] 2          -> root 1 |
| 0x40C | `FCB #0x4` | `00000004` | [0x40C] 4          -> root 2 |
| 0x410 | `FCB #0xF` | `0000000F` | [0x410] 15         -> root 3 |
| 0x414 | `FCB #0x10` | `00000010` | [0x414] 16         -> root 4 |
| 0x418 | `FCB #0x63` | `00000063` | [0x418] 99         -> root 9 |
| 0x41C | `FCB #0x64` | `00000064` | [0x41C] 100        -> root 10 |
| 0x420 | `FCB #0xF4240` | `000F4240` | [0x420] 1000000    -> root 1000 (0x3E8) |
| 0x424 | `FCB #0xFFFFFFFF` | `FFFFFFFF` | [0x424] 4294967295 -> root 65535 (0xFFFF) |
| 0x0 | `MOV R4, #0x400` | `00800400` | setup: R4 points at the next input |
| 0x4 | `MOV R5, #0x440` | `00A00440` | R5 points at the next result |
| 0x8 | `MOV R6, #0xA` | `00C0000A` | R6 counts the inputs left |
| 0xC | `LOAD R0, R4` | `80080000` | next_input: R0 contains the value to be square rooted |
| 0x10 | `MOV R1, #0x1` | `00200001` | sqrt_bit: |
| 0x14 | `LSL R1, R1, #0xF` | `0822000F` | Start by testing bit 2^15 |
| 0x18 | `MOV R2, #0x0` | `00400000` | R2 stores current accumulated root value |
| 0x1C | `ADD R3, R2, R1` | `62642000` | sqrt_loop: Add current root and test bit |
| 0x20 | `MUL R3, R3, R3` | `60666000` | Square result to check against input |
| 0x24 | `CMP R3, R0` | `75C60000` | Comparing to the input value... |
| 0x28 | `B.LS update_root` | `C320002C` | ...if less than or same, add test bit to our square root value |
| 0x2C | `LSR R1, R1, #0x1` | `0A220001` | sqrt_loop_after_update: Shift R1 right to check next bit |
| 0x30 | `CMP R1, #0x0` | `35C20000` | If this isn't the final shift (making R1 0)... |
| 0x34 | `B.NE sqrt_loop` | `C220FFE8` | ...continue loop... |
| 0x38 | `MOV R0, R2` | `40040000` | Otherwise move final result into R0 |
| 0x3C | `STOR R0, R5` | `820A0000` | Store the root in the results table |
| 0x40 | `ADD R4, R4, #0x4` | `22880004` | Move to the next input and result |
| 0x44 | `ADD R5, R5, #0x4` | `22AA0004` |  |
| 0x48 | `SUBS R6, R6, #0x1` | `34CC0001` | Stop after all 10 inputs |
| 0x4C | `B.NE next_input` | `C220FFC0` |  |
| 0x50 | `HALT` | `D0000000` |  |
| 0x54 | `ADD R2, R2, R1` | `62442000` | update_root: |
| 0x58 | `B sqrt_loop_after_update` | `C000FFD4` |  |
