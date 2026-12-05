# cp3_loop.asm (cp3_loop_tb)

[All programs](README.md)

Source: [cp3_loop.asm](../../testbenches/cp3_loop.asm), [cp3_loop.mem](../../testbenches/cp3_loop.mem), [cp3_loop.lst](../../testbenches/cp3_loop.lst)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x00 | `MOV R2, #0x0` | `00400000` |  |
| 0x04 | `MOV R0, #0x0` | `00000000` | start: |
| 0x08 | `MOV R1, #0x4` | `00200004` |  |
| 0x0C | `ADD R0, R0, #0x1` | `22000001` | inner: |
| 0x10 | `CMP R0, R1` | `75C02000` |  |
| 0x14 | `B.NE inner` | `C220FFF8` |  |
| 0x18 | `ADD R2, R2, #0x1` | `22440001` |  |
| 0x1C | `MOV R3, #0x100` | `00600100` | R3 = address of R2DATA (ORG below) |
| 0x20 | `STOR R2, R3` | `82460000` |  |
| 0x24 | `CMP R2, #0x2` | `35C40002` |  |
| 0x28 | `B.EQ done` | `C2000008` |  |
| 0x2C | `B start` | `C000FFD8` |  |
| 0x30 | `HALT` | `D0000000` | done: |
| 0x100 | `FCB #0x12345678` | `12345678` | R2DATA: |
