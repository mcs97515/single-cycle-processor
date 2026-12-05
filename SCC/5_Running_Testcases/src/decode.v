// Instruction decoder.
//
// What: splits a 32-bit instruction into its fields (registers, condition,
// immediate) and works out the control signals the datapath needs.
// Why: every other stage acts on these signals, so each instruction type is
// recognized in one place.
// How: the top bits pick the instruction group. Bits 31-30 give the type
// (data with immediate, data with register, load/store, branch/system), bit
// 29 is the S bit, and bits 28-25 pick the operation inside the group. The
// controls (register write, memory read and write, ALU B source, set flags,
// ALU operation) come from that classification. It also decodes microcode
// ROM words while a multiply or divide runs, since steer_inst picks which
// word arrives.
// PUSH and POP read R13 (the stack pointer) on read port 1. stack_unit
// does the rest.

module decode (
    input      [31:0] instruction,       // word from steer_inst (program or ROM)
    output reg [31:0] imm,               // bits 15-0, sign-extended
    output reg [3:0]  dest_reg,          // Rd, bits 24-21
    output reg [3:0]  op1_reg,           // Rs, bits 20-17 (R13 for PUSH/POP)
    output reg [3:0]  op2_reg,           // Rt, bits 16-13
    output reg [3:0]  condition,         // B.cond condition, bits 24-21
    output reg        is_branch,         // B or B.cond
    output reg        is_branch_uncond,  // B
    output reg        is_branch_cond,    // B.cond
    output reg        is_halt,           // HALT
    output reg        is_load,           // LOAD
    output reg        is_store,          // STOR
    output reg        is_alu_reg,        // ALU operation with a register (type 01, S bit set)
    output reg        is_alu_imm,        // ALU operation with an immediate (type 00, S bit set)
    output reg        is_mov,            // MOV #imm
    output reg        is_mul,            // MUL or MULS
    output reg        is_div,            // DIV or DIVS
    output reg        is_mov_reg,        // MOV register
    output reg        is_movf,           // MOVF
    output reg        is_movt,           // MOVT
    output reg        is_clr,            // CLR
    output reg        is_set,            // SET
    output reg        is_lsl,            // LSL
    output reg        is_lsr,            // LSR
    output reg        is_savf,           // SAVF
    output reg        is_push,           // PUSH
    output reg        is_pop,            // POP
    output reg        is_br,             // BR
    output reg        reads_dest,        // read port 2 reads Rd (STOR, MOVT, SAVF, BR, PUSH)
    output reg        reg_write_en,      // instruction writes a register
    output reg        mem_read_en,       // instruction reads memory (LOAD, POP)
    output reg        mem_write_en,      // instruction writes memory (STOR, PUSH)
    output reg        alu_src_imm,       // ALU B is the immediate
    output reg        set_flags,         // S suffix: update NZCV
    output reg [2:0]  alu_op             // ALU operation (ADD for LOAD/STOR)
);

    reg [1:0] ld1;      // bits 31-30: instruction type
    reg       s_bit;    // bit 29: S bit
    reg [3:0] ld2;      // bits 28-25: operation within the type
    reg [6:0] op7;      // bits 31-25: full opcode of the special instructions

    always @(*) begin
        // Fields. The immediate is sign-extended from 16 bits.
        imm       = {{16{instruction[15]}}, instruction[15:0]};
        dest_reg  = instruction[24:21];
        op1_reg   = instruction[20:17];
        op2_reg   = instruction[16:13];
        condition = instruction[24:21];

        ld1   = instruction[31:30];
        s_bit = instruction[29];
        ld2   = instruction[28:25];
        op7   = instruction[31:25];

        // Branch and system group (type 11): B, B.cond, BR, HALT.
        is_branch_uncond = (ld1 == 2'b11) && (ld2 == 4'b0000);
        is_branch_cond   = (ld1 == 2'b11) && (ld2 == 4'b0001);
        is_branch        = is_branch_uncond || is_branch_cond;
        is_br            = (ld1 == 2'b11) && (ld2 == 4'b0010);
        is_halt          = (op7 == 7'b1101000);

        // Load and store group (type 10).
        is_load  = (ld1 == 2'b10) && (ld2 == 4'b0000);
        is_store = (ld1 == 2'b10) && (ld2 == 4'b0001);

        // ALU instructions have the S bit set. Type 00 uses an immediate and
        // type 01 uses a second register.
        is_alu_imm = (ld1 == 2'b00) && (s_bit == 1'b1);
        is_alu_reg = (ld1 == 2'b01) && (s_bit == 1'b1);

        // MUL and MULS are ALU operation 000. The microcode handler starts a
        // multiply when it sees this, since the ALU has no multiplier.
        is_mul = (is_alu_imm || is_alu_reg) && (instruction[27:25] == 3'b000);

        // DIV and DIVS are ALU operation 111, which the ALU does not use.
        // They also run as microcode (ISA F2026.3).
        is_div = (is_alu_imm || is_alu_reg) && (instruction[27:25] == 3'b111);

        // Special instructions with an immediate (type 00, S bit clear).
        is_mov  = (op7 == 7'b0000000);
        is_movt = (op7 == 7'b0000001);
        is_clr  = (op7 == 7'b0000010);
        is_set  = (op7 == 7'b0000011);
        is_lsl  = (op7 == 7'b0000100);
        is_lsr  = (op7 == 7'b0000101);
        is_movf = (op7 == 7'b0000110);
        is_savf = (op7 == 7'b0001110);

        // Special instructions with a register (type 01, S bit clear).
        is_mov_reg = (op7 == 7'b0100000);
        is_push    = (op7 == 7'b0100001);
        is_pop     = (op7 == 7'b0100010);

        // PUSH and POP address the stack through R13, so read port 1 reads
        // R13 for them. Their encoding has no op1 field.
        if (is_push || is_pop)
            op1_reg = 4'd13;

        // Instructions that write a register. POP writes Rd here, and R13
        // through stack_unit and write port 2.
        reg_write_en = is_load || is_alu_imm || is_alu_reg || is_mov ||
                       is_mov_reg || is_movf || is_movt || is_clr ||
                       is_set || is_lsl || is_lsr || is_pop;

        // STOR, MOVT, SAVF, BR and PUSH also read their Rd field (the data to
        // store, the low half to keep, the flags to load, the branch base,
        // the value to push), so read port 2 reads Rd for them.
        reads_dest = is_store || is_movt || is_savf || is_br || is_push;

        mem_read_en  = is_load || is_pop;
        mem_write_en = is_store || is_push;

        // The ALU's B input is the immediate for ALU immediate instructions and
        // for the LOAD and STOR address (base plus offset).
        alu_src_imm = is_alu_imm || is_load || is_store;

        // Bit 28 means "set flags" only on ALU instructions. In other groups
        // the same bit is part of the opcode.
        set_flags = (is_alu_imm || is_alu_reg) && instruction[28];

        // ALU operation: bits 27-25 for ALU instructions, ADD for the LOAD and
        // STOR address, and 000 (result 0) for everything else.
        if (is_alu_imm || is_alu_reg)
            alu_op = instruction[27:25];
        else if (is_load || is_store)
            alu_op = 3'b001;
        else
            alu_op = 3'b000;
    end

endmodule
