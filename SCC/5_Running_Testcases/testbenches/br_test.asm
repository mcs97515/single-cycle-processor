; BR test: register branch, PC = Rd + imm.
;
; func (0x40) is called twice with BR, and it returns with BR R5. R5 holds the
; return address. Every BR also has a "B bad" right after it at PC+4, so
; branch_predict's look-ahead sees a B on the prefetch port. BR has to win
; over that prediction (steer_branch). A wrong turn lands on bad, which puts
; 0xBAD in R1 and halts.
;
;   0x0C BR R4          call func (Rd only)
;   0x18 BR R4          call func again, B bad at PC+4
;   0x28 BR R6, #-8     Rd plus a negative offset, 0x54 - 8 = 0x4C (done)
;   0x44 BR R5          return, B bad at PC+4
;
; Expected at HALT (PC 0x4C): R1 = 0x11, R2 = 2 (func ran twice), R5 = 0x20,
; R6 = 0x54, after 14 instructions.
;
; Labels cannot be immediates (see cp3_loop.asm), so the addresses are written
; literally. Check them against br_test.lst.

    ORG     #0x0;
    MOV     R1, #0x0;
    MOV     R5, #0x10;        return address for the first call
    MOV     R4, #0x40;        func
    BR      R4;               0x0C: call func
    ADD     R1, R1, #0x1;     0x10: first return lands here
    MOV     R5, #0x20;
    BR      R4;               0x18: call func
    B       bad;              0x1C: look-ahead B, must not be taken
    ADD     R1, R1, #0x10;    0x20: second return lands here
    MOV     R6, #0x54;
    BR      R6, #0x-8;        0x28: to 0x4C (done)
    B       bad;              0x2C
    B       bad;              0x30
    B       bad;              0x34
    B       bad;              0x38
    B       bad;              0x3C
func:
    ADD     R2, R2, #0x1;     0x40: count calls
    BR      R5;               0x44: return
    B       bad;              0x48: look-ahead B, must not be taken
done:
    HALT;                     0x4C
bad:
    MOV     R1, #0xBAD;       0x50
    HALT;
