; CP4 Program 3: the four multiply instructions (MUL/MULS, register and
; immediate forms) on small, zero, negative and 64-bit-result operands.
;
; Generated case list -- see cp4_mul_tb.v. Each case stores a 4-word record
; at R5 (starting 0x800, stride 0x10):
;     +0x0 low word (Rd)   +0x4 R12 (high word)   +0x8 MOVF flags   +0xC case #
; cp4_mul_tb.v compares every record with the class emulator's result
; (make emu MEM=cp4_mul) and checks that no other register is touched.
;
; Also covered after the table cases:
;   - plain MUL leaves the program's flags alone (CMP sets them first)
;   - Rd = Rs aliasing (MUL R0, R0, R1)
;   - Rd = R12 (MUL R12, R0, R1): R12 ends as the HIGH word, like the emulator
;   - MUL immediately followed by an unconditional B (look-ahead skip)
;   - the immediate itself #0 and #-1, for MUL and MULS (cases 25-28)
;   - sentinel registers R6-R11, R13, R15 never change

    ORG     #0x0;
    MOV32   R6, #0x60606060;      sentinels: must survive every multiply
    MOV32   R7, #0x70707070;
    MOV32   R8, #0x80808080;
    MOV32   R9, #0x90909090;
    MOV32   R10, #0xA0A0A0A0;
    MOV32   R11, #0xB0B0B0B0;
    MOV32   R13, #0xD0D0D0D0;
    MOV32   R15, #0xF0F0F0F0;
    MOV     R5, #0x800;           record pointer (past the code, which ends ~0x518)

; case 1: 3x7, MUL reg
    MOV32   R0, #0x3;
    MOV32   R1, #0x7;
    MUL     R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x1;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 2: 3x7, MUL imm
    MOV32   R0, #0x3;
    MUL     R2, R0, #0x7;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x2;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 3: 3x7, MULS reg
    MOV32   R0, #0x3;
    MOV32   R1, #0x7;
    MULS    R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x3;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 4: 3x7, MULS imm
    MOV32   R0, #0x3;
    MULS    R2, R0, #0x7;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x4;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 5: 0 x 100, MUL reg (A = 0)
    MOV32   R0, #0x0;
    MOV32   R1, #0x64;
    MUL     R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x5;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 6: 7x0, MUL reg (B=0)
    MOV32   R0, #0x7;
    MOV32   R1, #0x0;
    MUL     R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x6;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 7: 7x0, MULS reg -> Z
    MOV32   R0, #0x7;
    MOV32   R1, #0x0;
    MULS    R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x7;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 8: 0 x #100, MUL imm (A = 0)
    MOV32   R0, #0x0;
    MUL     R2, R0, #0x64;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x8;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 9: 0 x #100, MULS imm (A = 0) -> Z
    MOV32   R0, #0x0;
    MULS    R2, R0, #0x64;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x9;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 10: -1x2, MUL reg
    MOV32   R0, #0xFFFFFFFF;
    MOV32   R1, #0x2;
    MUL     R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0xA;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 11: -1x2, MULS reg
    MOV32   R0, #0xFFFFFFFF;
    MOV32   R1, #0x2;
    MULS    R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0xB;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 12: -1x#2, MUL imm
    MOV32   R0, #0xFFFFFFFF;
    MUL     R2, R0, #0x2;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0xC;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 13: -1x#2, MULS imm
    MOV32   R0, #0xFFFFFFFF;
    MULS    R2, R0, #0x2;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0xD;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 14: 2x-1, MUL reg (B<0)
    MOV32   R0, #0x2;
    MOV32   R1, #0xFFFFFFFF;
    MUL     R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0xE;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 15: 2x#-3, MULS imm (imm<0)
    MOV32   R0, #0x2;
    MULS    R2, R0, #0x-3;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0xF;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 16: -1x-1, MUL reg (R12)
    MOV32   R0, #0xFFFFFFFF;
    MOV32   R1, #0xFFFFFFFF;
    MUL     R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x10;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 17: -1x-1, MULS reg
    MOV32   R0, #0xFFFFFFFF;
    MOV32   R1, #0xFFFFFFFF;
    MULS    R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x11;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 18: 2^16x2^16, MULS reg
    MOV32   R0, #0x10000;
    MOV32   R1, #0x10000;
    MULS    R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x12;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 19: 0x7FFFFFFFx2, MULS reg
    MOV32   R0, #0x7FFFFFFF;
    MOV32   R1, #0x2;
    MULS    R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x13;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 20: big x big, MUL reg
    MOV32   R0, #0x12345678;
    MOV32   R1, #0x9ABCDEF0;
    MUL     R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x14;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 21: plain MUL keeps the program's flags (CMP 0-1 -> N=1 C=0, since 0 < 1)
    MOV     R0, #0x3;
    MOV     R1, #0x7;
    CMP     R14, #0x1;
    MUL     R2, R0, R1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x15;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 22: Rd = Rs aliasing -- MUL R0, R0, R1 (5 x 9)
    MOV     R0, #0x5;
    MOV     R1, #0x9;
    MUL     R0, R0, R1;
    MOV     R2, R0;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x16;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 23: Rd = R12 -- R12 ends as the HIGH word (-1 x 4: low FFFFFFFC, high FFFFFFFF).
; The spec says R12 must not be Rd, so the assembler warns here.
    MOV32   R0, #0xFFFFFFFF;
    MOV     R1, #0x4;
    MUL     R12, R0, R1;
    MOV     R2, R12;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x17;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 24: MUL immediately followed by B -- the B is skipped by look-ahead
    MOV     R0, #0x6;
    MOV     R1, #0x7;
    MUL     R2, R0, R1;
    B       after_poison;
    MOV     R2, #0xBAD;           poison: must never execute
after_poison:
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x18;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; cases 25-28: the IMMEDIATE itself is #0 or #-1 (checksheet items 9-10:
; "try a multiply by zero and -1"). Each plain MUL follows a MULS, so its
; record also shows MUL leaving that MULS's flags alone.
; case 25: 7x#0, MULS imm -> Z
    MOV     R0, #0x7;
    MULS    R2, R0, #0x0;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x19;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 26: 7x#0, MUL imm
    MOV     R0, #0x7;
    MUL     R2, R0, #0x0;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x1A;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 27: 7x#-1, MULS imm (signed product -7: R12 = 0xFFFFFFFF)
    MOV     R0, #0x7;
    MULS    R2, R0, #0x-1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x1B;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

; case 28: 7x#-1, MUL imm
    MOV     R0, #0x7;
    MUL     R2, R0, #0x-1;
    MOVF    R4;
    STOR    R2, R5, #0x0;
    STOR    R12, R5, #0x4;
    STOR    R4, R5, #0x8;
    MOV     R3, #0x1C;
    STOR    R3, R5, #0xC;
    ADD     R5, R5, #0x10;

    HALT;
