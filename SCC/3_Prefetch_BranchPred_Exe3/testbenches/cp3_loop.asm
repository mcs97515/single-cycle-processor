; CP3 simple loop program (CSEE 4290 F26, CP3 handout pseudocode)
; Author: Michael See (Group 3)
;
; Pseudocode -> ISA mapping:
;   Load 0 into R2                      MOV  R2, #0
;   Load 0 into R0         (start)      MOV  R0, #0
;   Load x04 into R1                    MOV  R1, #4
;   Add 1 to R0            (inner)      ADD  R0, R0, #1
;   If R0 ~= R1 branch to Add           CMP  R0, R1   (SUBS XZR, R0, R1 -> sets NZCV)
;                                       B.ne inner
;   Increment R2                        ADD  R2, R2, #1
;   Store R2 into R2Data                MOV  R3, #0x100   (address of R2DATA -- see note below)
;                                       STOR R2, R3
;   If R2 = 2, halt                     CMP  R2, #2
;                                       B.eq done
;   Jump to start                       B    start        (unconditional -- predicted in IF)
;                          (done)       HALT
;
; Note: the assembler parses any argument starting with "R" as a register, so
; the R2DATA label cannot be used as an immediate -- its address (0x100) is
; written literally, matching the ORG below.
;
; Expected result: R2DATA (mem[0x100]) = 0x00000002 at HALT.

    ORG     #0x0;
    MOV     R2, #0x0;
start:
    MOV     R0, #0x0;
    MOV     R1, #0x4;
inner:
    ADD     R0, R0, #0x1;
    CMP     R0, R1;
    B.ne    inner;
    ADD     R2, R2, #0x1;
    MOV     R3, #0x100;       R3 = address of R2DATA (ORG below)
    STOR    R2, R3;
    CMP     R2, #0x2;
    B.eq    done;
    B       start;
done:
    HALT;

    ORG     #0x100;
R2DATA:
    FCB     #0x12345678;
