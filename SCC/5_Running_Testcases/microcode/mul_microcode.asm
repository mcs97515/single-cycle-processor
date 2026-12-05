; Multiply and divide microcode: MUL/MULS (CP4) and DIV/DIVS (ISA F2026.3),
; register and immediate forms.
;
; Assembled by the class assembler (make ucode  ->  testbenches/mul_microcode.mem)
; and loaded into microcode_rom.v with $readmemh, per the CP4 handout ("load the
; uCode ROM using output from the assembler/parser").
;
; HOW THE HANDLER RUNS THIS CODE (see src/microcode_handler.v):
;   - When the program's current instruction is MUL/MULS/DIV/DIVS, the handler freezes
;     the PC, copies the operands into the microcode's own SCRATCHPAD registers,
;     and starts fetching from this ROM at the instruction's vector:
;         0x00 MUL  Rd, Rs, Rt      0x04 MUL  Rd, Rs, #imm
;         0x08 MULS Rd, Rs, Rt      0x0C MULS Rd, Rs, #imm
;         0x10 DIV  Rd, Rs, Rt      0x14 DIV  Rd, Rs, #imm
;         0x18 DIVS Rd, Rs, Rt      0x1C DIVS Rd, Rs, #imm
;     A DIV or DIVS by zero never starts a routine. The handler stops the
;     core with err_f = 2'b10 instead (see microcode_handler.v).
;   - Every register name below (R0..R15) means a SCRATCHPAD register while
;     microcode runs. Scratchpad registers are separate from the program's
;     R0..R15, so the routine cannot clobber program registers. R14 is still
;     XZR (reads 0). Flags set here (CMP/ANDS/ADDS) go to SCRATCHPAD flags, so the
;     program's NZCV is untouched -- except SAVF, which publishes flags to the
;     program (used only by MULS).
;   - On entry the handler has loaded:  R0 = A (value of Rs)
;                                       R1 = B (value of Rt, or the
;                                               sign-extended immediate)
;   - The routine leaves the 64-bit product in R3:R2 (R2 = low, R3 = high).
;   - HALT ends the routine ("micro-return"). The handler then writes
;     R2 -> the program's Rd and R3 -> program R12, and resumes at PC+4.
;
; ALGORITHM: unsigned shift-and-add, 32x32 -> 64 bits, then a correction to
; the high word so the result is the SIGNED product (ISA F2026.3). The low
; word is the same either way.
;     product = 0;  mcand = {0, A} (64 bits: R4:R0);  mplier = B (R1)
;     while mplier != 0:
;         if mplier[0]: product += mcand        (64-bit add with carry)
;         mcand  <<= 1                           (64-bit shift)
;         mplier >>= 1                           (logical)
; The loop stops as soon as the multiplier has no 1 bits left, so it runs at
; most 32 times, and a multiply by zero exits immediately.
;
; SIGNED HIGH WORD (MUL and MULS):
;     signed high = high - (A<0 ? B : 0) - (B<0 ? A : 0)
; It replaces R3 before the micro-return, so program R12 gets it.
;
; MULS FLAGS (same as the class emulator):
;     N = low[31]   Z = (low == 0)   C = (signed high != 0)
;     V = the signed product does not fit in 32 bits, which is when the
;         signed high word is not the sign-extension of low[31].
;
; Scratchpad register use:
;   R0 mcand low  R1 mplier  R2 product low  R3 product high  R4 mcand high
;   R6 copy of A  R7 copy of B  R9 scratch  R10 low[31]  R11 1 = MULS
;   R12 signed high  R13 sign-extension of low

    ORG     #0x0;
    B       mul_entry;           0x00 vector: MUL  Rd, Rs, Rt
    B       mul_entry;           0x04 vector: MUL  Rd, Rs, #imm
    B       muls_entry;          0x08 vector: MULS Rd, Rs, Rt
    B       muls_entry;          0x0C vector: MULS Rd, Rs, #imm
    B       div_entry;           0x10 vector: DIV  Rd, Rs, Rt
    B       div_entry;           0x14 vector: DIV  Rd, Rs, #imm
    B       divs_entry;          0x18 vector: DIVS Rd, Rs, Rt
    B       divs_entry;          0x1C vector: DIVS Rd, Rs, #imm
mul_entry:
    MOV     R11, #0x0;           no flags wanted
    B       core;
muls_entry:
    MOV     R11, #0x1;           MULS: compute and publish flags after the loop
core:
    MOV     R6, R0;              keep the original A and B for the MULS V flag
    MOV     R7, R1;
    MOV     R2, #0x0;            product = 0
    MOV     R3, #0x0;
    MOV     R4, #0x0;            mcand high word = 0
loop:
    CMP     R1, #0x0;            stop once the multiplier has no 1 bits left
    B.eq    product_done;
    ANDS    R9, R1, #0x1;        test the multiplier's low bit
    B.eq    no_add;
    ADDS    R2, R2, R0;          product += mcand (low word, sets carry)
    B.cc    no_carry;
    ADD     R3, R3, #0x1;        carry into the high word
no_carry:
    ADD     R3, R3, R4;          high word += mcand high
no_add:
    LSR     R9, R0, #0x1F;       mcand <<= 1 across both words:
    LSL     R4, R4, #0x1;          high = (high << 1) | (low >> 31)
    OR      R4, R4, R9;
    LSL     R0, R0, #0x1;          low  = low << 1
    LSR     R1, R1, #0x1;        mplier >>= 1
    B       loop;
product_done:
    MOV     R12, R3;             signed high = high ...
    CMP     R6, #0x0;
    B.pl    a_pos;
    SUB     R12, R12, R7;        ... - B   when A < 0
a_pos:
    CMP     R7, #0x0;
    B.pl    b_pos;
    SUB     R12, R12, R6;        ... - A   when B < 0
b_pos:
    CMP     R11, #0x0;           plain MUL: done, flags untouched
    B.eq    finish;
    LSR     R10, R2, #0x1F;      N = low[31]
    LSL     R9, R10, #0x3;       R9 = flag word, bits N=3 Z=2 C=1 V=0
    CMP     R2, #0x0;            Z = (low == 0)
    B.ne    z_done;
    OR      R9, R9, #0x4;
z_done:
    CMP     R12, #0x0;           C = (signed high != 0)
    B.eq    c_done;
    OR      R9, R9, #0x2;
c_done:
    SUB     R13, R14, R10;       R13 = 0 - low[31] = sign-extension of low (0 or -1)
    CMP     R12, R13;            V = (signed high != sign-extension of low)
    B.eq    v_done;
    OR      R9, R9, #0x1;
v_done:
    SAVF    R9;                  publish NZCV to the program's flags
finish:
    MOV     R3, R12;             return the signed high word
    HALT;                        micro-return: handler commits R2 -> Rd, R3 -> R12

; DIVIDE (DIV, DIVS). On entry R0 = A (dividend) and R1 = B (divisor, never 0).
; Signed division, quotient truncated toward zero, remainder with the sign of
; the dividend (ISA F2026.3):
;     q, r = unsigned divide of |A| by |B| (32 restoring steps)
;     r = -r when A < 0
;     q = -q when the signs of A and B differ
; 0x80000000 / -1 gives q = 0x80000000 and r = 0 with no special case. The
; unsigned compare in the loop uses C as the carry out (C = 1 when a >= b).
; DIVS flags: N = q[31], Z = (q == 0), C = 0, V = signed overflow, which is
; when A and B have the same sign but q came out negative (only
; 0x80000000 / -1).
;
; Scratchpad register use:
;   R2 quotient  R3 remainder  R4 |A|, shifted out one bit per step  R5 |B|
;   R6 copy of A  R7 copy of B  R8 step count  R9, R10 scratch  R11 1 = DIVS
div_entry:
    MOV     R11, #0x0;           no flags wanted
    B       div_core;
divs_entry:
    MOV     R11, #0x1;           DIVS: compute and publish flags after the loop
div_core:
    MOV     R6, R0;              keep the original A and B for the signs
    MOV     R7, R1;
    MOV     R4, R0;              R4 = |A|
    CMP     R6, #0x0;
    B.pl    div_a_pos;
    SUB     R4, R14, R6;
div_a_pos:
    MOV     R5, R1;              R5 = |B|
    CMP     R7, #0x0;
    B.pl    div_b_pos;
    SUB     R5, R14, R7;
div_b_pos:
    MOV     R2, #0x0;            quotient = 0
    MOV     R3, #0x0;            remainder = 0
    MOV     R8, #0x20;           32 steps
div_loop:
    LSR     R9, R4, #0x1F;       remainder = (remainder << 1) | top bit of |A|
    LSL     R3, R3, #0x1;
    OR      R3, R3, R9;
    LSL     R4, R4, #0x1;
    LSL     R2, R2, #0x1;        quotient <<= 1
    CMP     R3, R5;              LO: remainder < |B| (unsigned), no subtract
    B.lo    div_next;
    SUB     R3, R3, R5;
    OR      R2, R2, #0x1;
div_next:
    SUBS    R8, R8, #0x1;
    B.ne    div_loop;
    CMP     R6, #0x0;            remainder takes the sign of A
    B.pl    div_r_done;
    SUB     R3, R14, R3;
div_r_done:
    XORS    R9, R6, R7;          MI: the signs of A and B differ
    B.pl    div_q_done;
    SUB     R2, R14, R2;
div_q_done:
    CMP     R11, #0x0;           plain DIV: done, flags untouched
    B.eq    div_finish;
    LSR     R10, R2, #0x1F;      N = quotient[31]
    LSL     R9, R10, #0x3;       R9 = flag word, bits N=3 Z=2 C=1 V=0 (C stays 0)
    CMP     R2, #0x0;            Z = (quotient == 0)
    B.ne    div_z_done;
    OR      R9, R9, #0x4;
div_z_done:
    XORS    R10, R6, R7;         V only when the signs match ...
    B.mi    div_v_done;
    CMP     R2, #0x0;            ... and the quotient is negative
    B.pl    div_v_done;
    OR      R9, R9, #0x1;
div_v_done:
    SAVF    R9;                  publish NZCV to the program's flags
div_finish:
    HALT;                        micro-return: handler commits R2 -> Rd, R3 -> R12
