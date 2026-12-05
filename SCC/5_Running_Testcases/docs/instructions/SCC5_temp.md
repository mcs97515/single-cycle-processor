# SCC5_temp.asm (Group 1, CP5 testcase)

[All programs](README.md)

Source: [SCC5_temp.asm](../../testbenches/SCC5_temp.asm), [SCC5_temp.mem](../../testbenches/SCC5_temp.mem), [SCC5_temp.lst](../../testbenches/SCC5_temp.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x0 | `MOV R1, #0x19` | `00200019` | setup: Input sensor reading |
| 0x4 | `MOV R2, #0xFF` | `004000FF` | Mask sensor reading (pretend upper 2 bytes are other information) |
| 0x8 | `MOV R3, #0x4650` | `00604650` |  |
| 0xC | `MOV R4, #0x5` | `00800005` |  |
| 0x10 | `MOV R5, #0x2` | `00A00002` |  |
| 0x14 | `NOP` | `C8000000` | convert: |
| 0x18 | `AND R1, R1, R2` | `66224000` | Apply mask to sensor data |
| 0x1C | `MULS R1, R1, R3` | `70226000` | Multiply by 9/5 or 1.8 times 10000 for more precision |
| 0x20 | `DIV R1, R1, R4` | `6E228000` | Divide by 5 |
| 0x24 | `DIVS R1, R1, R5` | `7E22A000` | Divide by 2 |
| 0x28 | `DIVS R1, R1, #0xA` | `3E22000A` | Divide by 10. The 18000 is now 180 |
| 0x2C | `ADD R1, R1, #0xC80` | `22220C80` | Add 3200 (32 degree offset from conversion formula) |
| 0x30 | `OR R1, R1, #0x-8000` | `28228000` | Set bit 15 high |
| 0x34 | `XORS R1, R1, #0x0` | `3A220000` | Update flags for verification, R1 contains temp in F |
| 0x38 | `HALT` | `D0000000` |  |
