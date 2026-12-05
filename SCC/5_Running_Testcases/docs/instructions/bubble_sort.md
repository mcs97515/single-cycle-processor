# bubble_sort.asm (bubble_sort_tb)

[All programs](README.md)

Source: [bubble_sort.asm](../../testbenches/bubble_sort.asm), [bubble_sort.mem](../../testbenches/bubble_sort.mem), [bubble_sort.lst](../../testbenches/bubble_sort.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x400 | `FCB #0x5` | `00000005` |  |
| 0x404 | `FCB #0x3` | `00000003` |  |
| 0x408 | `FCB #0x7` | `00000007` |  |
| 0x40C | `FCB #0x1` | `00000001` |  |
| 0x410 | `FCB #0x4` | `00000004` |  |
| 0x414 | `FCB #0x9` | `00000009` |  |
| 0x418 | `FCB #0x6` | `00000006` |  |
| 0x41C | `FCB #0x8` | `00000008` |  |
| 0x420 | `FCB #0x2` | `00000002` |  |
| 0x424 | `FCB #0xA` | `0000000A` |  |
| 0x00 | `MOV R0, #0x400` | `00000400` | setup: |
| 0x04 | `MOV R4, #0x400` | `00800400` | R4 placeholder for array |
| 0x08 | `MOV R5, #0x9` | `00A00009` | length of array |
| 0x0C | `MOV R7, #0x0` | `00E00000` | loop count value |
| 0x10 | `CMP R5, #0x0` | `35CA0000` | mainloop: |
| 0x14 | `B.EQ exit` | `C2000054` | exit if length is zero |
| 0x18 | `LOAD R1, R4` | `80280000` | initial pointer to array |
| 0x1C | `CMP R5, R7` | `75CAE000` | iter: |
| 0x20 | `B.EQ iterexit` | `C2000018` | exit pass if count = length |
| 0x24 | `B compare` | `C0000028` |  |
| 0x28 | `ADD R4, R4, #0x4` | `22880004` | compreturn: increment array pointer by 4 |
| 0x2C | `ADD R7, R7, #0x1` | `22EE0001` | increment count |
| 0x30 | `LOAD R1, R4` | `80280000` | set value from pointer |
| 0x34 | `B iter` | `C000FFE8` |  |
| 0x38 | `SUB R4, R4, R4` | `64888000` | iterexit: |
| 0x3C | `MOV R4, #0x400` | `00800400` | reset address to current first value |
| 0x40 | `SUB R5, R5, #0x1` | `24AA0001` | subtract one from length |
| 0x44 | `CLR R7` | `04E00000` | reset count to 0 |
| 0x48 | `B mainloop` | `C000FFC8` |  |
| 0x4C | `LOAD R2, R4, #0x4` | `80480004` | compare: load second value to compare |
| 0x50 | `CMP R2, R1` | `75C42000` | compare two values |
| 0x54 | `B.MI swap` | `C2800008` | swap if b - a < 0 |
| 0x58 | `B compreturn` | `C000FFD0` |  |
| 0x5C | `STOR R1, R4, #0x4` | `82280004` | swap: #store value one in address two |
| 0x60 | `STOR R2, R4` | `82480000` | #store value two in address one |
| 0x64 | `B compreturn` | `C000FFC4` |  |
| 0x68 | `HALT` | `D0000000` | exit: |
