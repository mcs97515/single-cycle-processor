; CP5: PUSH and POP (ISA F2026.3), see cp5_stack_tb.v.
;
; The stack is 16 words at the top of the 64 KB memory: 0xFFC0 (empty) up to
; 0x10000 (full). R13 starts at 0xFFC0. Results are stored as words from
; 0x800. The expected value is in the comment on each STOR.

    ORG     #0x0;
    MOV     R5, #0x800;           result pointer

; 1. reset state
    STOR    R13, R5, #0x0;        0x0000FFC0  R13 starts at the stack base
    MOVF    R4;
    STOR    R4, R5, #0x4;         0x00000000  S = 0

; 2. push three, pop three (last in, first out). PUSH and POP keep NZCV.
    MOV     R0, #0x11;
    MOV     R1, #0x22;
    MOV     R2, #0x33;
    CMP     R14, #0x1;            flags = 1000
    PUSH    R0;
    PUSH    R1;
    PUSH    R2;
    MOVF    R4;
    STOR    R4, R5, #0x8;         0x00000008  NZCV unchanged, S = 0
    STOR    R13, R5, #0xC;        0x0000FFCC  three words pushed
    MOV     R6, #0xFFC0;
    LOAD    R3, R6;
    STOR    R3, R5, #0x10;        0x00000011  first push at the base
    LOAD    R3, R6, #0x8;
    STOR    R3, R5, #0x14;        0x00000033  third push at base + 8
    POP     R7;
    POP     R8;
    POP     R9;
    STOR    R7, R5, #0x18;        0x00000033
    STOR    R8, R5, #0x1C;        0x00000022
    STOR    R9, R5, #0x20;        0x00000011
    STOR    R13, R5, #0x24;       0x0000FFC0  back to empty

; 3. POP on an empty stack gives 0 and leaves R13 alone
    MOV     R7, #0x7777;
    POP     R7;
    STOR    R7, R5, #0x28;        0x00000000
    STOR    R13, R5, #0x2C;       0x0000FFC0
    MOVF    R4;
    STOR    R4, R5, #0x30;        0x00000008  NZCV still from the CMP

; 4. fill the stack: S stays 0 for 15 pushes and is set by the 16th
    MOV     R0, #0x100;           values 0x100, 0x101, ...
    MOV     R1, #0xF;
fill:
    PUSH    R0;
    ADD     R0, R0, #0x1;
    SUBS    R1, R1, #0x1;
    B.ne    fill;
    MOVF    R4;
    STOR    R4, R5, #0x34;        0x00000006  15 pushed: S = 0 (Z, C from the SUBS)
    PUSH    R0;                   16th push: 0x10F
    MOVF    R4;
    STOR    R4, R5, #0x38;        0x00000016  S = 1
    STOR    R13, R5, #0x3C;       0x00010000  full

; 5. PUSH while full overwrites the top word. R13 and S do not change.
    MOV     R0, #0xAAAA;
    PUSH    R0;
    STOR    R13, R5, #0x40;       0x00010000
    MOV     R6, #0xFFFC;
    LOAD    R3, R6;
    STOR    R3, R5, #0x44;        0x0000AAAA  top word replaced
    MOVF    R4;
    STOR    R4, R5, #0x48;        0x00000016  S still 1

; 6. one POP: the overwritten top word, S cleared
    POP     R7;
    STOR    R7, R5, #0x4C;        0x0000AAAA
    STOR    R13, R5, #0x50;       0x0000FFFC
    MOVF    R4;
    STOR    R4, R5, #0x54;        0x00000006  S = 0

; 7. pop the other 15 (0x10E down to 0x100) and add them up
    CLR     R2;
    MOV     R1, #0xF;
drain:
    POP     R7;
    ADD     R2, R2, R7;
    SUBS    R1, R1, #0x1;
    B.ne    drain;
    STOR    R2, R5, #0x58;        0x00000F69  0x100 + ... + 0x10E
    STOR    R13, R5, #0x5C;       0x0000FFC0  empty again

; 8. S through SAVF and MOVF. MULS and DIVS end with a microcode SAVF,
;    which must leave S alone.
    MOV     R0, #0x1F;
    SAVF    R0;
    MOVF    R4;
    STOR    R4, R5, #0x60;        0x0000001F  S and NZCV all set
    MOV     R0, #0x10;
    SAVF    R0;                   S = 1, NZCV = 0000
    MOV     R1, #0x3;
    MOV     R2, #0x4;
    MULS    R3, R1, R2;
    MOVF    R4;
    STOR    R4, R5, #0x64;        0x00000010  S kept by MULS
    DIVS    R3, R2, R1;
    MOVF    R4;
    STOR    R4, R5, #0x68;        0x00000010  S kept by DIVS
    SAVF    R14;
    MOVF    R4;
    STOR    R4, R5, #0x6C;        0x00000000  SAVF clears S

; 9. PUSH R13 stores the old R13. POP R13 takes the popped value.
    PUSH    R13;
    STOR    R13, R5, #0x70;       0x0000FFC4
    MOV     R6, #0xFFC0;
    LOAD    R3, R6;
    STOR    R3, R5, #0x74;        0x0000FFC0  the value pushed
    POP     R13;
    STOR    R13, R5, #0x78;       0x0000FFC0
    HALT;
