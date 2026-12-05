# SCC5_receipt_calculator.asm (Group 4, CP5 testcase)

[All programs](README.md)

Source: [SCC5_receipt_calculator.asm](../../testbenches/SCC5_receipt_calculator.asm), [SCC5_receipt_calculator.mem](../../testbenches/SCC5_receipt_calculator.mem), [SCC5_receipt_calculator.lst](../../testbenches/SCC5_receipt_calculator.lst)

Instructions only: the 1212 FCB data words (input records at 0x1000, OVERFLOW string at 0x2E00, expected records at 0x3000) are in the .asm file.

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x0 | `MOV R11, #0x2F00` | `01602F00` | start: |
| 0x4 | `STOR R13, R11` | `83B60000` | Capture the implementation's initial stack base. |
| 0x8 | `MOV R7, #0x1000` | `00E01000` | Input record pointer; formatter preserves R7-R10. |
| 0xC | `MOV R8, #0x2000` | `01002000` | Output record pointer. |
| 0x10 | `MOV R9, #0x9` | `01200009` | Remaining receipts. |
| 0x14 | `MOV R0, R8` | `40100000` | loop_receipts: |
| 0x18 | `MOV R1, #0x40` | `00200040` |  |
| 0x1C | `STOR R14, R0` | `83C00000` | clear_record: |
| 0x20 | `ADD R0, R0, #0x4` | `22000004` |  |
| 0x24 | `SUBS R1, R1, #0x1` | `34220001` |  |
| 0x28 | `B.NE clear_record` | `C220FFF4` |  |
| 0x2C | `LOAD R0, R7` | `800E0000` |  |
| 0x30 | `LOAD R1, R7, #0x4` | `802E0004` |  |
| 0x34 | `MUL R2, R0, R1` | `60402000` | Required microcoded multiplication in application. |
| 0x38 | `STOR R2, R8` | `82500000` |  |
| 0x3C | `STOR R12, R8, #0x4` | `83900004` | Check the high result as well as the low word. |
| 0x40 | `LOAD R0, R7, #0x8` | `800E0008` |  |
| 0x44 | `LOAD R1, R7, #0xC` | `802E000C` |  |
| 0x48 | `MUL R3, R0, R1` | `60602000` |  |
| 0x4C | `STOR R3, R8, #0x8` | `82700008` |  |
| 0x50 | `STOR R12, R8, #0xC` | `8390000C` |  |
| 0x54 | `LOAD R0, R8, #0x4` | `80100004` |  |
| 0x58 | `CMP R0, #0x0` | `35C00000` |  |
| 0x5C | `B.NE product_overflow` | `C22000A0` |  |
| 0x60 | `CMP R12, #0x0` | `35D80000` |  |
| 0x64 | `B.NE product_overflow` | `C2200098` |  |
| 0x68 | `CMP R2, #0x0` | `35C40000` |  |
| 0x6C | `B.MI product_overflow` | `C2800090` | High=0 is insufficient if low exceeds INT_MAX. |
| 0x70 | `CMP R3, #0x0` | `35C60000` |  |
| 0x74 | `B.MI product_overflow` | `C2800088` |  |
| 0x78 | `ADDS R4, R2, R3` | `72846000` |  |
| 0x7C | `MOVF R5` | `0CA00000` |  |
| 0x80 | `STOR R5, R8, #0xE0` | `82B000E0` | MOVF/STOR must preserve flags for B.VS. |
| 0x84 | `B.VS sum_overflow` | `C2C00060` |  |
| 0x88 | `LOAD R6, R7, #0x10` | `80CE0010` |  |
| 0x8C | `CMP R6, #0x0` | `35CC0000` |  |
| 0x90 | `B.EQ no_fee` | `C2000014` |  |
| 0x94 | `ADDS R4, R4, #0x19` | `32880019` | Optional fixed handling charge: 25 cents. |
| 0x98 | `MOVF R5` | `0CA00000` |  |
| 0x9C | `STOR R5, R8, #0xE4` | `82B000E4` |  |
| 0xA0 | `B.VS fee_overflow` | `C2C00050` |  |
| 0xA4 | `STOR R4, R8, #0x10` | `82900010` | no_fee: |
| 0xA8 | `LOAD R0, R8` | `80100000` |  |
| 0xAC | `ADD R1, R8, #0x20` | `22300020` |  |
| 0xB0 | `MOV R10, #0xB8` | `014000B8` | Explicit software return address. |
| 0xB4 | `B format_money` | `C0000124` |  |
| 0xB8 | `LOAD R0, R8, #0x8` | `80100008` | after_item_a: |
| 0xBC | `ADD R1, R8, #0x60` | `22300060` |  |
| 0xC0 | `MOV R10, #0xC8` | `014000C8` |  |
| 0xC4 | `B format_money` | `C0000114` |  |
| 0xC8 | `LOAD R0, R8, #0x10` | `80100010` | after_item_b: |
| 0xCC | `ADD R1, R8, #0xA0` | `223000A0` |  |
| 0xD0 | `MOV R10, #0xD8` | `014000D8` |  |
| 0xD4 | `B format_money` | `C0000104` |  |
| 0xD8 | `MOV R0, #0x3` | `00000003` | after_total: |
| 0xDC | `STOR R0, R8, #0x1C` | `8210001C` | All three distinct BR continuations completed. |
| 0xE0 | `B done_receipt` | `C0000048` |  |
| 0xE4 | `STOR R4, R8, #0x10` | `82900010` | sum_overflow: Keep the raw wrapped sum for diagnosis. |
| 0xE8 | `MOV R0, #0x1` | `00000001` |  |
| 0xEC | `B overflow_message` | `C0000014` |  |
| 0xF0 | `STOR R4, R8, #0x10` | `82900010` | fee_overflow: |
| 0xF4 | `MOV R0, #0x2` | `00000002` |  |
| 0xF8 | `B overflow_message` | `C0000008` |  |
| 0xFC | `MOV R0, #0x3` | `00000003` | product_overflow: Total stays zero; adding invalid products skipped. |
| 0x100 | `STOR R0, R8, #0x14` | `82100014` | overflow_message: |
| 0x104 | `MOV R0, #0x2E00` | `00002E00` |  |
| 0x108 | `ADD R1, R8, #0xA0` | `223000A0` |  |
| 0x10C | `MOV R2, #0x9` | `00400009` | Copy word characters "OVERFLOW" and terminator. |
| 0x110 | `LOAD R3, R0` | `80600000` | copy_overflow: |
| 0x114 | `STOR R3, R1` | `82620000` |  |
| 0x118 | `ADD R0, R0, #0x4` | `22000004` |  |
| 0x11C | `ADD R1, R1, #0x4` | `22220004` |  |
| 0x120 | `SUBS R2, R2, #0x1` | `34440001` |  |
| 0x124 | `B.NE copy_overflow` | `C220FFEC` |  |
| 0x128 | `MOV R11, #0x2F00` | `01602F00` | done_receipt: |
| 0x12C | `LOAD R0, R11` | `80160000` |  |
| 0x130 | `SUB R0, R13, R0` | `641A0000` |  |
| 0x134 | `STOR R0, R8, #0x18` | `82100018` | Zero proves the formatter left the stack balanced. |
| 0x138 | `LOAD R0, R11, #0xC` | `8016000C` |  |
| 0x13C | `ADD R0, R0, #0x1` | `22000001` |  |
| 0x140 | `STOR R0, R11, #0xC` | `8216000C` |  |
| 0x144 | `ADD R7, R7, #0x14` | `22EE0014` |  |
| 0x148 | `ADD R8, R8, #0x100` | `23100100` |  |
| 0x14C | `SUBS R9, R9, #0x1` | `35320001` |  |
| 0x150 | `B.NE loop_receipts` | `C220FEC4` |  |
| 0x154 | `MOV R0, #0x2000` | `00002000` |  |
| 0x158 | `MOV R1, #0x3000` | `00203000` |  |
| 0x15C | `MOV R2, #0x240` | `00400240` |  |
| 0x160 | `CLR R3` | `04600000` |  |
| 0x164 | `LOAD R4, R0` | `80800000` | check_loop: |
| 0x168 | `LOAD R5, R1` | `80A20000` |  |
| 0x16C | `CMP R4, R5` | `75C8A000` |  |
| 0x170 | `B.EQ word_ok` | `C2000008` |  |
| 0x174 | `ADD R3, R3, #0x1` | `22660001` |  |
| 0x178 | `ADD R0, R0, #0x4` | `22000004` | word_ok: |
| 0x17C | `ADD R1, R1, #0x4` | `22220004` |  |
| 0x180 | `SUBS R2, R2, #0x1` | `34440001` |  |
| 0x184 | `B.NE check_loop` | `C220FFE0` |  |
| 0x188 | `MOV R11, #0x2F00` | `01602F00` |  |
| 0x18C | `STOR R3, R11, #0x4` | `82760004` |  |
| 0x190 | `LOAD R4, R11` | `80960000` |  |
| 0x194 | `SUB R4, R13, R4` | `649A8000` |  |
| 0x198 | `STOR R4, R11, #0x14` | `82960014` |  |
| 0x19C | `CMP R3, #0x0` | `35C60000` |  |
| 0x1A0 | `B.NE fail` | `C220002C` |  |
| 0x1A4 | `CMP R4, #0x0` | `35C80000` |  |
| 0x1A8 | `B.NE fail` | `C2200024` |  |
| 0x1AC | `LOAD R4, R11, #0x10` | `80960010` |  |
| 0x1B0 | `CMP R4, #0xF` | `35C8000F` | Five valid receipts, three helper calls each. |
| 0x1B4 | `B.NE fail` | `C2200018` |  |
| 0x1B8 | `LOAD R4, R11, #0xC` | `8096000C` |  |
| 0x1BC | `CMP R4, #0x9` | `35C80009` |  |
| 0x1C0 | `B.NE fail` | `C220000C` |  |
| 0x1C4 | `MOV R4, #0x600D` | `0080600D` |  |
| 0x1C8 | `B verdict` | `C0000008` |  |
| 0x1CC | `MOV R4, #0xBAD` | `00800BAD` | fail: |
| 0x1D0 | `STOR R4, R11, #0x8` | `82960008` | verdict: |
| 0x1D4 | `HALT` | `D0000000` |  |
| 0x1D8 | `DIV R4, R0, #0x64` | `2E800064` | format_money: Dollars in R4; cents in R12. |
| 0x1DC | `MOV R5, R12` | `40B80000` | Preserve cents before another DIV overwrites R12. |
| 0x1E0 | `MOV R3, #0x24` | `00600024` | '$' |
| 0x1E4 | `STOR R3, R1` | `82620000` |  |
| 0x1E8 | `ADD R1, R1, #0x4` | `22220004` |  |
| 0x1EC | `CLR R2` | `04400000` |  |
| 0x1F0 | `DIV R4, R4, #0xA` | `2E88000A` | extract_digits: |
| 0x1F4 | `PUSH R12` | `43800000` | Least significant digit is extracted first. |
| 0x1F8 | `ADD R2, R2, #0x1` | `22440001` |  |
| 0x1FC | `CMP R4, #0x0` | `35C80000` |  |
| 0x200 | `B.NE extract_digits` | `C220FFF0` | Runs once for zero dollars too. |
| 0x204 | `POP R3` | `44600000` | emit_digits: Last extracted digit is displayed first. |
| 0x208 | `OR R3, R3, #0x30` | `28660030` | Digit 0..9 to ASCII '0'..'9'. |
| 0x20C | `STOR R3, R1` | `82620000` |  |
| 0x210 | `ADD R1, R1, #0x4` | `22220004` |  |
| 0x214 | `SUBS R2, R2, #0x1` | `34440001` |  |
| 0x218 | `B.NE emit_digits` | `C220FFEC` |  |
| 0x21C | `MOV R3, #0x2E` | `0060002E` | '.' |
| 0x220 | `STOR R3, R1` | `82620000` |  |
| 0x224 | `ADD R1, R1, #0x4` | `22220004` |  |
| 0x228 | `DIV R6, R5, #0xA` | `2ECA000A` | Always output TWO cents digits, including zeros. |
| 0x22C | `OR R6, R6, #0x30` | `28CC0030` |  |
| 0x230 | `STOR R6, R1` | `82C20000` |  |
| 0x234 | `OR R3, R12, #0x30` | `28780030` |  |
| 0x238 | `STOR R3, R1, #0x4` | `82620004` |  |
| 0x23C | `STOR R14, R1, #0x8` | `83C20008` |  |
| 0x240 | `MOV R11, #0x2F00` | `01602F00` |  |
| 0x244 | `LOAD R2, R11, #0x10` | `80560010` |  |
| 0x248 | `ADD R2, R2, #0x1` | `22440001` |  |
| 0x24C | `STOR R2, R11, #0x10` | `82560010` |  |
| 0x250 | `BR R10` | `C5400000` | Absolute address, with no automatic link register. |
| 0x254 | `HALT` | `D0000000` | Unreachable guard after BR. |
