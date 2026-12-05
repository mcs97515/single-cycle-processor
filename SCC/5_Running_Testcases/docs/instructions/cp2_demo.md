# cp2_demo.mem (cp2_demo_tb, re-run on the CP5 core)

[All programs](README.md)

Source: [cp2_demo.mem](../../testbenches/cp2_demo.mem)

| Address | Instruction | Encoding | Notes |
|---|---|---|---|
| 0x00 | `LOAD R5, R9, #0x30` | `80B20030` |  |
| 0x04 | `STOR R6, R10, #0x40` | `82D40040` |  |
| 0x08 | `ADD R7, R1, R2` | `62E24000` | register form |
| 0x0C | `ADD R8, R3, #0x64` | `23060064` | look-ahead sees the B at 0x10 |
| 0x10 | `B #0x8` | `C0000008` | skipped: 0x0C goes to 0x18 |
| 0x14 | `ADD R15, R0, #0xBAD` | `23E00BAD` | poison word, never fetched |
| 0x18 | `B.eq #0x4` | `C2000004` | Z=0, not taken, falls through |
| 0x1C | `HALT` | `D0000000` |  |
