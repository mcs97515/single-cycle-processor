; CP5: divide by zero (DIV, register form). See cp5_div0_tb.v.
; ISA F2026.3: the CPU enters ERROR (err_f = 2'b10) and halts without
; writing a quotient or remainder. Rd, R12, the flags and memory must keep
; their values, and the STOR after the divide must never run.

    ORG     #0x0;
    MOV32   R12, #0xC12C12C1;     R12 before the divide: must not get a remainder
    MOV     R5, #0x1234;          Rd before the divide: must not change
    MOV     R6, #0x800;
    STOR    R5, R6;               marker at 0x800
    MOV     R0, #0x64;            dividend 100
    MOV     R1, #0x0;             divisor register = 0
    CMP     R14, #0x1;            flags = 1000 (N): must not change
    DIV     R5, R0, R1;           divide by zero: ERROR, nothing written
    STOR    R5, R6, #0x4;         must never run: 0x804 stays 0
    HALT;
