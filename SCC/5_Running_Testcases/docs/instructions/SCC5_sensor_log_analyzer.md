# SCC5_sensor_log_analyzer.asm (Group 2, CP5 testcase)

[All programs](README.md)

Source: [SCC5_sensor_log_analyzer.asm](../../testbenches/SCC5_sensor_log_analyzer.asm), [SCC5_sensor_log_analyzer.mem](../../testbenches/SCC5_sensor_log_analyzer.mem), [SCC5_sensor_log_analyzer.lst](../../testbenches/SCC5_sensor_log_analyzer.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x1000 | `FCB #0x000000D7` | `000000D7` | _sensor_data: |
| 0x1004 | `FCB #0xFFFFFFDD` | `FFFFFFDD` |  |
| 0x1008 | `FCB #0x00000078` | `00000078` |  |
| 0x100C | `FCB #0xFFFFFFF6` | `FFFFFFF6` |  |
| 0x1010 | `FCB #0x0000012C` | `0000012C` |  |
| 0x1014 | `FCB #0x0000002D` | `0000002D` |  |
| 0x1018 | `FCB #0xFFFFFFB0` | `FFFFFFB0` |  |
| 0x101C | `FCB #0x000000FA` | `000000FA` |  |
| 0x1020 | `FCB #0x0000B0F0` | `0000B0F0` |  |
| 0x0 | `MOV R0, #0x1000` | `00001000` | _setup: R0 = Base memory address of the sensor readings |
| 0x4 | `MOV R1, #0x8` | `00200008` | R1 = Total number of readings |
| 0x8 | `MOV R2, #0x0` | `00400000` | R2 = Loop index counter |
| 0xC | `MOV R3, #0x0` | `00600000` | R3 = Running sum of readings (signed) |
| 0x10 | `MOV R10, #0x1100` | `01401100` | R10 = Base memory address of the output area |
| 0x14 | `MOV R11, #0x0` | `01600000` | R11 = Alarm bitmask accumulator |
| 0x18 | `MOV R7, #0x1` | `00E00001` | R7 = Walking bit (1 << index) used to build the alarm mask |
| 0x1C | `CMP R2, R1` | `75C42000` | _pass1_loop: Compare loop index (R2) against total count (R1) |
| 0x20 | `B.GE _pass1_done` | `C3400048` | If index >= count, first pass is finished |
| 0x24 | `LSL R9, R2, #0x2` | `09240002` | R9 = R2 * 4 (byte offset of current reading) |
| 0x28 | `ADD R9, R0, R9` | `63212000` | R9 = Absolute address of current reading |
| 0x2C | `LOAD R4, R9` | `80920000` | R4 = Signed reading in tenths of a degree C |
| 0x30 | `ADD R3, R3, R4` | `62668000` | Sum += reading |
| 0x34 | `MUL R5, R4, #0x9` | `20A80009` | R5 = C * 9 |
| 0x38 | `DIVS R5, R5, #0x5` | `3EAA0005` | R5 = (C * 9) / 5 (signed immediate divide) |
| 0x3C | `ADD R5, R5, #0x140` | `22AA0140` | R5 = Fahrenheit in tenths (adds the 32.0 degree offset) |
| 0x40 | `LSL R9, R2, #0x2` | `09240002` | R9 = R2 * 4 |
| 0x44 | `ADD R9, R10, R9` | `63352000` | R9 = output base + offset |
| 0x48 | `ADD R9, R9, #0x40` | `23320040` | R9 = address inside the Fahrenheit array |
| 0x4C | `STOR R5, R9` | `82B20000` | Store converted reading |
| 0x50 | `CMP R4, #0xC8` | `35C800C8` | Compare reading against alarm threshold |
| 0x54 | `B.LE _no_alarm` | `C3A00008` | If reading <= 200 (signed), no alarm for this sensor |
| 0x58 | `OR R11, R11, R7` | `6976E000` | Set this sensor's bit in the alarm mask (register OR) |
| 0x5C | `LSL R7, R7, #0x1` | `08EE0001` | _no_alarm: Move walking bit to the next sensor |
| 0x60 | `ADD R2, R2, #0x1` | `22440001` | Increment loop counter |
| 0x64 | `B _pass1_loop` | `C000FFB8` | Process next reading |
| 0x68 | `DIVS R6, R3, R1` | `7EC62000` | _pass1_done: R6 = Mean (signed register divide), R12 = remainder |
| 0x6C | `MOV R7, R12` | `40F80000` | R7 = Remainder, copied out of R12 before another MUL/DIV overwrites it |
| 0x70 | `STOR R6, R10` | `82D40000` | Output +0x00 = Mean |
| 0x74 | `ADD R9, R10, #0x4` | `23340004` | R9 = address of output +0x04 |
| 0x78 | `STOR R7, R9` | `82F20000` | Output +0x04 = Mean remainder |
| 0x7C | `MULS R8, R6, R1` | `710C2000` | R8 = Mean * Count (signed register multiply, upper bits go to R12) |
| 0x80 | `ADD R8, R8, R7` | `6310E000` | R8 = Reconstructed sum |
| 0x84 | `MOV R2, #0x0` | `00400000` | R2 = Status word (index register is free until pass 2) |
| 0x88 | `CMP R8, R3` | `75D06000` | Compare reconstructed sum against the true sum |
| 0x8C | `B.EQ _mean_verified` | `C2000008` | If equal, the divide was correct |
| 0x90 | `OR R2, R2, #0x8` | `28440008` | Status bit 3 = mean verification error |
| 0x94 | `ADD R9, R10, #0xC` | `2334000C` | _mean_verified: R9 = address of output +0x0C |
| 0x98 | `STOR R11, R9` | `83720000` | Output +0x0C = Alarm mask |
| 0x9C | `CMP R11, #0x0` | `35D60000` | Were any alarms raised? |
| 0xA0 | `B.EQ _no_any_alarm` | `C2000008` | If mask is zero skip |
| 0xA4 | `OR R2, R2, #0x1` | `28440001` | Status bit 0 = at least one sensor in alarm (immediate OR) |
| 0xA8 | `XORS R8, R11, #0xFF` | `3B1600FF` | _no_any_alarm: R8 = OK mask (invert the 8 sensor bits); Z=1 only if all sensors in alarm |
| 0xAC | `B.NE _not_all_alarm` | `C2200008` | If any sensor is OK, skip |
| 0xB0 | `OR R2, R2, #0x2` | `28440002` | Status bit 1 = all sensors in alarm |
| 0xB4 | `ADD R9, R10, #0x10` | `23340010` | _not_all_alarm: R9 = address of output +0x10 |
| 0xB8 | `STOR R8, R9` | `83120000` | Output +0x10 = OK mask |
| 0xBC | `AND R9, R11, R8` | `67370000` | Alarm mask AND OK mask must always be zero (register AND) |
| 0xC0 | `CMP R9, #0x0` | `35D20000` | Check for overlap |
| 0xC4 | `B.EQ _masks_consistent` | `C2000008` | No overlap, the masks are consistent |
| 0xC8 | `OR R2, R2, #0x4` | `28440004` | Status bit 2 = mask consistency error |
| 0xCC | `ADD R9, R10, #0x24` | `23340024` | _masks_consistent: R9 = address of output +0x24 |
| 0xD0 | `STOR R2, R9` | `82520000` | Output +0x24 = Status word |
| 0xD4 | `MOV R2, #0x0` | `00400000` | Reset loop index |
| 0xD8 | `MOV R3, #0x0` | `00600000` | R3 = Sum of squared deviations (reuse sum register) |
| 0xDC | `CMP R2, R1` | `75C42000` | _pass2_loop: Compare loop index against total count |
| 0xE0 | `B.GE _pass2_done` | `C3400024` | If index >= count, second pass is finished |
| 0xE4 | `LSL R9, R2, #0x2` | `09240002` | R9 = R2 * 4 |
| 0xE8 | `ADD R9, R0, R9` | `63212000` | R9 = Absolute address of current reading |
| 0xEC | `LOAD R4, R9` | `80920000` | R4 = Signed reading |
| 0xF0 | `SUB R5, R4, R6` | `64A8C000` | R5 = Deviation from mean (may be negative) |
| 0xF4 | `MULS R5, R5, R5` | `70AAA000` | R5 = Deviation squared (signed register multiply, always positive) |
| 0xF8 | `ADD R3, R3, R5` | `6266A000` | Accumulate squared deviation |
| 0xFC | `ADD R2, R2, #0x1` | `22440001` | Increment loop counter |
| 0x100 | `B _pass2_loop` | `C000FFDC` | Process next reading |
| 0x104 | `DIV R3, R3, R1` | `6E662000` | _pass2_done: R3 = Variance (unsigned register divide, sum of squares is non-negative) |
| 0x108 | `ADD R9, R10, #0x8` | `23340008` | R9 = address of output +0x08 |
| 0x10C | `STOR R3, R9` | `82720000` | Output +0x08 = Variance |
| 0x110 | `LSL R9, R1, #0x2` | `09220002` | R9 = Count * 4 |
| 0x114 | `ADD R9, R0, R9` | `63212000` | R9 = Address just past the readings (holds the log duration) |
| 0x118 | `LOAD R4, R9` | `80920000` | R4 = Log duration in seconds |
| 0x11C | `DIV R8, R4, R1` | `6F082000` | R8 = Average sampling interval = duration / count (unsigned register divide) |
| 0x120 | `ADD R9, R10, #0x20` | `23340020` | R9 = address of output +0x20 |
| 0x124 | `STOR R8, R9` | `83120000` | Output +0x20 = Average interval in seconds |
| 0x128 | `DIV R5, R4, #0xE10` | `2EA80E10` | R5 = Hours (unsigned immediate divide), R12 = seconds left over |
| 0x12C | `MOV R4, R12` | `40980000` | R4 = Seconds left after removing whole hours (read from remainder register) |
| 0x130 | `DIV R7, R4, #0x3C` | `2EE8003C` | R7 = Minutes (unsigned immediate divide), R12 = seconds left over |
| 0x134 | `MOV R4, R12` | `40980000` | R4 = Remaining seconds (0-59) |
| 0x138 | `ADD R9, R10, #0x14` | `23340014` | R9 = address of output +0x14 |
| 0x13C | `STOR R5, R9` | `82B20000` | Output +0x14 = Hours |
| 0x140 | `ADD R9, R10, #0x18` | `23340018` | R9 = address of output +0x18 |
| 0x144 | `STOR R7, R9` | `82F20000` | Output +0x18 = Minutes |
| 0x148 | `ADD R9, R10, #0x1C` | `2334001C` | R9 = address of output +0x1C |
| 0x14C | `STOR R4, R9` | `82920000` | Output +0x1C = Seconds |
| 0x150 | `MOV R7, #0xA` | `00E0000A` | R7 = Divisor held in a register for the register divide |
| 0x154 | `MOV R2, #0x0` | `00400000` | R2 = Number of digits produced |
| 0x158 | `DIV R5, R3, R7` | `6EA6E000` | _push_digits: R5 = Quotient = value / 10 (unsigned register divide), R12 = remainder |
| 0x15C | `MOV R8, R12` | `41180000` | R8 = Remainder = current decimal digit (0-9) |
| 0x160 | `PUSH R8` | `43000000` | Push digit onto the stack |
| 0x164 | `ADD R2, R2, #0x1` | `22440001` | Count the digit |
| 0x168 | `MOV R3, R5` | `406A0000` | Value = Quotient |
| 0x16C | `CMP R3, #0x0` | `35C60000` | Any digits left? |
| 0x170 | `B.NE _push_digits` | `C220FFE8` | Keep going until the quotient reaches zero |
| 0x174 | `ADD R9, R10, #0x28` | `23340028` | R9 = address of output +0x28 |
| 0x178 | `STOR R2, R9` | `82520000` | Output +0x28 = Number of digits |
| 0x17C | `ADD R9, R10, #0x80` | `23340080` | R9 = Address of the ASCII output buffer |
| 0x180 | `CMP R2, #0x0` | `35C40000` | _pop_digits: Any digits left on the stack? |
| 0x184 | `B.EQ _digits_done` | `C200001C` | If none remain, finish |
| 0x188 | `POP R8` | `45000000` | Pop digit (now most significant digit first) |
| 0x18C | `ADD R8, R8, #0x30` | `23100030` | Convert 0-9 to ASCII '0'-'9' |
| 0x190 | `STOR R8, R9` | `83120000` | Store ASCII character |
| 0x194 | `ADD R9, R9, #0x4` | `23320004` | Advance buffer pointer by one word |
| 0x198 | `SUB R2, R2, #0x1` | `24440001` | One fewer digit on the stack |
| 0x19C | `B _pop_digits` | `C000FFE4` | Pop next digit |
| 0x1A0 | `MOV R8, #0x0` | `01000000` | _digits_done: Null terminator value |
| 0x1A4 | `STOR R8, R9` | `83120000` | Terminate ASCII string |
| 0x1A8 | `HALT` | `D0000000` | Terminate execution |
