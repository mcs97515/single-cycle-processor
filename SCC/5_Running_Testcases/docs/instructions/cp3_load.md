# cp3_load.asm (cp3_load_tb)

[All programs](README.md)

Source: [cp3_load.asm](../../testbenches/cp3_load.asm), [cp3_load.mem](../../testbenches/cp3_load.mem), [cp3_load.lst](../../testbenches/cp3_load.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x00 | `MOV R1, #0x200` | `00200200` | R1 = address of DATA |
| 0x04 | `LOAD R2, R1` | `80420000` | register form: R2 = mem[0x200] = 0xCAFE |
| 0x08 | `ADD R3, R2, #0x1` | `22640001` | R3 = 0xCAFF |
| 0x0C | `STOR R3, R1, #0x4` | `82620004` | offset form: mem[0x204] = R3. clk_en held low 3 cycles. |
| 0x10 | `LOAD R4, R1, #0x4` | `80820004` | R4 = 0xCAFF |
| 0x14 | `ADD R5, R5, #0x1` | `22AA0001` | clk_en held low 3 cycles; must add once |
| 0x18 | `HALT` | `D0000000` |  |
| 0x200 | `DATA: FCB #0x0000CAFE` | `0000CAFE` | data |
| 0x204 | `FCB #0x00000000` | `00000000` | data, overwritten with 0xCAFF |
