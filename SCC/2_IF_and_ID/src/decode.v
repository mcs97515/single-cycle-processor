// MAIN FILE - INSTRUCTION DECODE MODULE
//
// Field extraction plus CP2's "meaningful controls" (single_cycle_computer_
// reference.md "Instruction Encoding" is the source for every bit range
// below; verified against the class's real instructions.json opcode table
// in that doc's Ground Truth section).
//
// Classification covers the six instruction categories CP2's demo requires
// (Load, Store, ALU register-to-register, ALU immediate, unconditional
// branch, conditional branch) plus HALT. It is NOT exhaustive over the full
// ISA yet -- the Special-instruction group (MOV/MOVT/MOVF/SAVF/CLR/SET/LSL/
// LSR/PUSH/POP/register-MOV, all decoded via bit 29 = 0 on a Data-type
// instruction) isn't classified or controlled here yet. That's expected per
// the CP2 handout ("this is not exhaustive... you should be working on the
// complete ISA, of course") -- flagged as follow-up work, not a CP2 gap.

module decode(
    input [31:0] instruction,
    output [31:0] imm,
    output [3:0] dest_reg,
    output [3:0] op1_reg,
    output [3:0] op2_reg,
    output [3:0] condition,
    output is_branch,
    output is_branch_uncond,
    output is_branch_cond,
    output is_halt,
    output is_load,
    output is_store,
    output is_alu_reg,
    output is_alu_imm,
    output reg_write_en,
    output mem_read_en,
    output mem_write_en,
    output alu_src_imm,
    output set_flags,
    output [2:0] alu_op
);

assign imm       = {{16{instruction[15]}}, instruction[15:0]};
assign dest_reg  = instruction[24:21];
assign op1_reg   = instruction[20:17];
assign op2_reg   = instruction[16:13];
assign condition = instruction[24:21];

// -- 1st/2nd-level decode (bits 31-30 / 29 / 28-25) --
wire [1:0] ld1   = instruction[31:30];
wire       s_bit = instruction[29];
wire [3:0] ld2   = instruction[28:25];

// SYS/BRANCH (1LD=11): 0000=B, 0001=B.cond, ..., 1000=HALT
assign is_branch_uncond = (ld1 == 2'b11) && (ld2 == 4'b0000);
assign is_branch_cond   = (ld1 == 2'b11) && (ld2 == 4'b0001);
assign is_branch        = is_branch_uncond || is_branch_cond;
assign is_halt          = (instruction[31:25] == 7'b1101000);

// LD/ST (1LD=10): 0000=LOAD, 0001=STOR
assign is_load  = (ld1 == 2'b10) && (ld2 == 4'b0000);
assign is_store = (ld1 == 2'b10) && (ld2 == 4'b0001);

// Data|Immediate / Data|Register, ALU functions only (S bit = 1).
// (S=0 on a Data-type instruction is a Special instruction -- MOV/MOVT/
// MOVF/SAVF/CLR/SET/LSL/LSR/PUSH/POP/register-MOV -- not classified here yet.)
assign is_alu_imm = (ld1 == 2'b00) && (s_bit == 1'b1);
assign is_alu_reg = (ld1 == 2'b01) && (s_bit == 1'b1);

// -- Meaningful controls derived from the classification above --
assign reg_write_en = is_load || is_alu_imm || is_alu_reg;
assign mem_read_en  = is_load;
assign mem_write_en = is_store;

// ALU's B operand comes from the immediate for ALU-immediate ops and for
// LOAD/STOR's base+offset address calc; from op2_reg for ALU-register ops.
assign alu_src_imm  = is_alu_imm || is_load || is_store;

// bit 28 is "set flags" only on true ALU instructions (Data type, S=1) --
// for every other instruction type that bit means something else entirely.
assign set_flags = (is_alu_imm || is_alu_reg) && instruction[28];

// ALU operation select: real ALU-OC bits (27-25) for ALU instructions;
// forced to Add (001) for LOAD/STOR's address adder; don't-care (000)
// for anything else (branches, HALT, unclassified Special instructions).
assign alu_op = (is_alu_imm || is_alu_reg) ? instruction[27:25] :
                (is_load || is_store)      ? 3'b001 :
                                              3'b000;

endmodule
