    ORG     #0x400;
    FCB     #0x0;   ; [0x400] MUL low result
    FCB     #0x0;   ; [0x404] MUL high result (from R12)
    FCB     #0x0;   ; [0x408] first POP result (should be last value pushed, LIFO)
    FCB     #0x0;   ; [0x40C] second POP result (should be first value pushed)
    FCB     #0x0;   ; [0x410] MOVF snapshot once the stack is full (S bit expected set)
    FCB     #0x0;   ; [0x414] MOVF snapshot after one POP from full (S bit expected clear)
    FCB     #0x0;   ; [0x418] MULS #1 (pos*pos, no overflow) low
    FCB     #0x0;   ; [0x41C] MULS #1 high (R12)
    FCB     #0x0;   ; [0x420] MULS #1 MOVF (expect V=0)
    FCB     #0x0;   ; [0x424] MULS #2 (-1 * 2) low
    FCB     #0x0;   ; [0x428] MULS #2 high (R12)
    FCB     #0x0;   ; [0x42C] MULS #2 MOVF (expect V=1: R12 not sign-ext of low)
    FCB     #0x0;   ; [0x430] MULS #3 (0x10000*0x10000, pos overflow) low
    FCB     #0x0;   ; [0x434] MULS #3 high (R12)
    FCB     #0x0;   ; [0x438] MULS #3 MOVF (expect V=1, C=1)
    ORG     #0x0;
setup:
    ; --- MUL 64-bit split: 0x80000000 * 2 = 0x100000000 -> low=0x0, high=0x1
    MOV     R1, #0x0;
    MOVT    R1, #0x8000;
    MOV     R2, #0x2;
    MUL     R3, R1, R2;
    MOV     R4, #0x400;
    STOR    R3, R4;
    MOV     R4, #0x404;
    STOR    R12, R4;

    ; --- PUSH/POP LIFO order
    MOV     R5, #0xAA;
    PUSH    R5;
    MOV     R5, #0xBB;
    PUSH    R5;
    POP     R6;
    MOV     R4, #0x408;
    STOR    R6, R4;
    POP     R6;
    MOV     R4, #0x40C;
    STOR    R6, R4;

    ; --- Fill the 16-word stack from empty, check S via MOVF
    MOV     R7, #0x1;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    PUSH    R7;
    MOVF    R8;
    MOV     R4, #0x410;
    STOR    R8, R4;
    POP     R9;
    MOVF    R10;
    MOV     R4, #0x414;
    STOR    R10, R4;

    ; --- MULS #1: 0x2 * 0x3 = 0x6, both positive, fits -> V expect 0
    MOV     R1, #0x2;
    MULS    R3, R1, #0x3;
    MOV     R4, #0x418;
    STOR    R3, R4;
    MOV     R4, #0x41C;
    STOR    R12, R4;
    MOVF    R8;
    MOV     R4, #0x420;
    STOR    R8, R4;

    ; --- MULS #2: 0xFFFFFFFF (-1) * 2 -> unsigned product 0x1FFFFFFFE
    ;     low=0xFFFFFFFE, high=0x1 (not the sign-extension of low's sign bit,
    ;     which would need high=0xFFFFFFFF) -> V expect 1
    MOV     R1, #0xFFFF;
    MOVT    R1, #0xFFFF;
    MULS    R3, R1, #0x2;
    MOV     R4, #0x424;
    STOR    R3, R4;
    MOV     R4, #0x428;
    STOR    R12, R4;
    MOVF    R8;
    MOV     R4, #0x42C;
    STOR    R8, R4;

    ; --- MULS #3: 0x10000 * 0x10000 = 0x100000000, positive operands but
    ;     result doesn't fit in 32 bits -> low=0, high=1 -> V expect 1, C expect 1
    MOV     R1, #0x0;
    MOVT    R1, #0x1;
    MULS    R3, R1, R1;
    MOV     R4, #0x430;
    STOR    R3, R4;
    MOV     R4, #0x434;
    STOR    R12, R4;
    MOVF    R8;
    MOV     R4, #0x438;
    STOR    R8, R4;

    HALT;
