; CP3 LOAD / write-back / clk_en integration program
; Author: Michael See (Group 3)
;
; Exercises what cp3_loop.asm doesn't: LOAD in both forms (register and
; offset), the LOAD write-back path, a store through an offset, and an
; instruction the testbench pauses on with clk_en = 0 (the ADD at 0x14 must
; still execute exactly once).
;
; Expected at HALT (also produced by the class emulator, make emu MEM=cp3_load):
;   R2 = 0x0000CAFE   (LOAD from DATA)
;   R3 = 0x0000CAFF
;   R4 = 0x0000CAFF   (LOAD back what was stored)
;   R5 = 1            (paused ADD ran once)
;   mem[0x204] = 0x0000CAFF

    ORG     #0x0;
    MOV     R1, #0x200;       R1 = address of DATA
    LOAD    R2, R1;           R2 = mem[0x200]
    ADD     R3, R2, #0x1;     R3 = R2 + 1
    STOR    R3, R1, #0x4;     mem[0x204] = R3
    LOAD    R4, R1, #0x4;     R4 = mem[0x204]
    ADD     R5, R5, #0x1;     testbench holds clk_en low here -- must add once
    HALT;

    ORG     #0x200;
DATA:
    FCB     #0x0000CAFE;
    FCB     #0x00000000;
