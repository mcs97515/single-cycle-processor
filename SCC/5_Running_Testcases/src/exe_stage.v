// Execute stage. Structural only: instances and wires.
//
// What: the ALU, the shifter and the B.cond decision.
// Why: every arithmetic, logic and shift result, and every conditional
// branch decision, comes from here.
// How: steer_alu_b picks the immediate or read port 2 as the ALU's B input.
// The ALU result is also the data memory address for LOAD and STOR, since
// decode forces ADD for those. branch_resolve checks the B.cond condition
// against the current flags.

module exe_stage (
    input  [31:0] op1_data,        // Rs value (read port 1)
    input  [31:0] op2_data,        // Rt or Rd value (read port 2)
    input  [31:0] imm,             // decode's immediate
    input         alu_src_imm,     // ALU B is the immediate
    input  [2:0]  alu_op,          // ALU operation
    input         is_lsr,          // 1 for LSR, 0 for LSL
    input         is_branch_cond,  // current instruction is B.cond
    input  [3:0]  condition,       // B.cond condition
    input         flag_n,          // program or scratchpad N
    input         flag_z,          // program or scratchpad Z
    input         flag_c,          // program or scratchpad C
    input         flag_v,          // program or scratchpad V
    output [31:0] alu_result,      // ALU result, also the LOAD/STOR address
    output [31:0] alu_b,           // ALU B operand
    output [31:0] shift_result,    // LSL/LSR result
    output        alu_n,           // ALU N
    output        alu_z,           // ALU Z
    output        alu_c,           // ALU C
    output        alu_v,           // ALU V
    output        cond_taken       // B.cond taken
);

    steer_alu_b u_steer_alu_b (
        .op2_data    (op2_data),
        .imm         (imm),
        .alu_src_imm (alu_src_imm),
        .alu_b       (alu_b)
    );

    alu u_alu (
        .a      (op1_data),
        .b      (alu_b),
        .alu_op (alu_op),
        .result (alu_result),
        .n      (alu_n),
        .z      (alu_z),
        .c      (alu_c),
        .v      (alu_v)
    );

    shifter u_shifter (
        .a      (op1_data),
        .imm    (imm),
        .is_lsr (is_lsr),
        .result (shift_result)
    );

    branch_resolve u_branch_resolve (
        .is_branch_cond (is_branch_cond),
        .condition      (condition),
        .n              (flag_n),
        .z              (flag_z),
        .c              (flag_c),
        .v              (flag_v),
        .cond_taken     (cond_taken)
    );

endmodule
