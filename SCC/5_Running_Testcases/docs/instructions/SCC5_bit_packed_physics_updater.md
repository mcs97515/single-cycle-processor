# SCC5_bit_packed_physics_updater.asm (Group 2, CP4 program)

[All programs](README.md)

Source: [SCC5_bit_packed_physics_updater.asm](../../testbenches/SCC5_bit_packed_physics_updater.asm), [SCC5_bit_packed_physics_updater.mem](../../testbenches/SCC5_bit_packed_physics_updater.mem), [SCC5_bit_packed_physics_updater.lst](../../testbenches/SCC5_bit_packed_physics_updater.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x1000 | `FCB #0x0300E032` | `0300E032` | _entity_data: |
| 0x1004 | `FCB #0x01E16450` | `01E16450` |  |
| 0x1008 | `FCB #0x00000000` | `00000000` |  |
| 0x100C | `FCB #0x016FDC78` | `016FDC78` |  |
| 0x1010 | `FCB #0x0112320A` | `0112320A` |  |
| 0x1014 | `FCB #0x03C3E040` | `03C3E040` |  |
| 0x1018 | `FCB #0x01707896` | `01707896` |  |
| 0x101C | `FCB #0x030EE001` | `030EE001` |  |
| 0x1020 | `FCB #0x0151DD64` | `0151DD64` |  |
| 0x1024 | `FCB #0x024C5014` | `024C5014` |  |
| 0x0 | `MOV R0, #0x1000` | `00001000` | _setup: R0 = Base memory address where entity data resides |
| 0x4 | `MOV R1, #0xA` | `0020000A` | R1 = Total entities to process |
| 0x8 | `MOV R2, #0x0` | `00400000` | R2 = Loop index counter |
| 0xC | `CMP R2, R1` | `75C42000` | _entity_loop: Compare loop index (R2) against total count (R1) |
| 0x10 | `B.GE _update_done` | `C34000C4` | If index >= total count, terminate the update loop |
| 0x14 | `LSL R9, R2, #0x2` | `09240002` | R9 = R2 * 4 (4 byte offset based current index) |
| 0x18 | `ADD R9, R0, R9` | `63212000` | R9 = R0 + R9 (Absolute address of current entity word) |
| 0x1C | `LOAD R3, R9` | `80720000` | R3 = Load 32-bit packed entity word from memory address in R9 |
| 0x20 | `LSR R4, R3, #0x18` | `0A860018` | Shift bit 24 down to position 0 (bits 24-31 now at 0-7) |
| 0x24 | `ANDS R4, R4, #0x1` | `36880001` | Isolate bit 0 (Active Flag) and set condition flags |
| 0x28 | `B.EQ _next_entity` | `C20000A4` | Skip inactive bits |
| 0x2C | `AND R4, R3, #0xFF` | `268600FF` | R4 = Extract lower 8 bits (X Position, range 0-255) |
| 0x30 | `LSR R5, R3, #0x8` | `0AA60008` | Shift Y position down from bits 8-15 to position 0-7 |
| 0x34 | `AND R5, R5, #0xFF` | `26AA00FF` | R5 = Extract 8 bits (Y Position, range 0-255) |
| 0x38 | `LSR R6, R3, #0x14` | `0AC60014` | Shift Y Velocity from bits 20-23 down to position 0-3 |
| 0x3C | `AND R6, R6, #0xF` | `26CC000F` | Isolate lower 4 bits (raw unsigned 4-bit representation) |
| 0x40 | `XOR R6, R6, #0x8` | `2ACC0008` | Toggle sign bit (bit 3) to adjust bias |
| 0x44 | `SUB R6, R6, #0x8` | `24CC0008` | Subtract 8 to complete sign-extension (-8 to +7) |
| 0x48 | `LSR R7, R3, #0x10` | `0AE60010` | Shift X Velocity from bits 16-19 down to position 0-3 |
| 0x4C | `AND R7, R7, #0xF` | `26EE000F` | Isolate lower 4 bits |
| 0x50 | `XOR R7, R7, #0x8` | `2AEE0008` | Toggle sign bit (bit 3) to adjust bias |
| 0x54 | `SUB R7, R7, #0x8` | `24EE0008` | Subtract 8 to complete sign-extension (-8 to +7) |
| 0x58 | `ADD R6, R6, #0x1` | `22CC0001` | Increase downward Y Velocity by 1 (Gravity step) |
| 0x5C | `CMP R6, #0x7` | `35CC0007` | Check if Y Velocity exceeds max terminal velocity (7) |
| 0x60 | `B.LE _apply_movement` | `C3A00008` | If Y Velocity <= 7, proceed to apply movement |
| 0x64 | `MOV R6, #0x7` | `00C00007` | Clamp downward Y Velocity to maximum cap of 7 |
| 0x68 | `ADD R4, R4, R7` | `6288E000` | _apply_movement: New X = Current X + X Velocity |
| 0x6C | `ADD R5, R5, R6` | `62AAC000` | New Y = Current Y + Y Velocity |
| 0x70 | `MOV R8, #0x1` | `01000001` | Prepare bitmask value |
| 0x74 | `LSL R8, R8, #0x19` | `09100019` | R8 = (1 << 25), bitmask for Grounded flag (bit 25) |
| 0x78 | `NOT R10, R8` | `6D500000` | Invert mask (all 1s except 0 at bit 25) |
| 0x7C | `AND R3, R3, R10` | `66674000` | Clear bit 25 in R3 (Reset "Is Grounded" to 0) |
| 0x80 | `CMP R5, #0xE0` | `35CA00E0` | Compare new Y position against floor boundary (Y = 224) |
| 0x84 | `B.LT _repack_data` | `C3600010` | If Y < 224 (above floor), proceed to repacking |
| 0x88 | `MOV R5, #0xE0` | `00A000E0` | Clamp Y position to floor boundary (224) |
| 0x8C | `MOV R6, #0x0` | `00C00000` | Reset Y Velocity to 0 (stop falling) |
| 0x90 | `OR R3, R3, R8` | `68670000` | Set Grounded flag (bit 25 = 1) using pre-calculated mask |
| 0x94 | `LSR R3, R3, #0x18` | `0A660018` | _repack_data: Shift upper byte (Flags) down to bits 0-7, clearing lower 24 bits |
| 0x98 | `LSL R3, R3, #0x18` | `08660018` | Shift Flags back to bits 24-31 (leaving bits 0-23 as zeros) |
| 0x9C | `AND R4, R4, #0xFF` | `268800FF` | Ensure X coordinate wraps within 8 bits (0-255) |
| 0xA0 | `OR R3, R3, R4` | `68668000` | Pack X Position into bits 0-7 |
| 0xA4 | `AND R5, R5, #0xFF` | `26AA00FF` | Ensure Y coordinate wraps within 8 bits |
| 0xA8 | `LSL R5, R5, #0x8` | `08AA0008` | Move Y Position to bits 8-15 |
| 0xAC | `OR R3, R3, R5` | `6866A000` | Pack Y Position into bits 8-15 |
| 0xB0 | `AND R7, R7, #0xF` | `26EE000F` | Mask X Velocity to 4 bits |
| 0xB4 | `LSL R7, R7, #0x10` | `08EE0010` | Move X Velocity to bits 16-19 |
| 0xB8 | `OR R3, R3, R7` | `6866E000` | Pack X Velocity into bits 16-19 |
| 0xBC | `AND R6, R6, #0xF` | `26CC000F` | Mask Y Velocity to 4 bits |
| 0xC0 | `LSL R6, R6, #0x14` | `08CC0014` | Move Y Velocity to bits 20-23 |
| 0xC4 | `OR R3, R3, R6` | `6866C000` | Pack Y Velocity into bits 20-23 |
| 0xC8 | `STOR R3, R9` | `82720000` | Store updated 32-bit entity word back into RAM address R9 |
| 0xCC | `ADD R2, R2, #0x1` | `22440001` | _next_entity: Increment loop counter (R2++) |
| 0xD0 | `B _entity_loop` | `C000FF3C` | Unconditional branch to process next entity in array |
| 0xD4 | `HALT` | `D0000000` | _update_done: Terminate execution |
