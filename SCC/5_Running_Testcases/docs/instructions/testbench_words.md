# Instruction Words Driven Directly by Testbenches

[All programs](README.md)

| Encoding | Instruction | Used in |
|---|---|---|
| `C00003F8` | `B #0x3F8` | scc_branch_tb, branch_predict_tb: forward current-slot B |
| `C000FBFC` | `B #-0x404` | scc_branch_tb, branch_predict_tb: backward B, sign extension |
| `C0000034` | `B #0x34` | scc_branch_tb: B at PC+4 (look-ahead) |
| `C2200100` | `B.ne #0x100` | scc_branch_tb: taken B.cond beats look-ahead |
| `C0000010 / C0000040` | `B #0x10 / B #0x40` | branch_predict_tb: both slots B, current wins |
| `C2200008 / C220FFF8` | `B.ne #0x8 / B.ne #-0x8` | branch_predict_tb: B.cond never predicted |
| `C4600000` | `BR R3` | branch_predict_tb: BR never predicted |
| `00A0BEEF` | `MOV R5, #0xBEEF` | decode_tb: MOV |
| `02A0BEEF` | `MOVT R5, #0xBEEF` | decode_tb: not MOV (bit 25) |
| `22A20001` | `ADD R5, R1, #0x1` | decode_tb: not MOV (S bit) |
| `00000000` | `MOV R0, #0x0` | decode_tb: all-zero word |
