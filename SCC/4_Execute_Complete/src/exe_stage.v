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
    input  [31:0] op1_data,
    input  [31:0] op2_data,
    input  [31:0] imm,
    input         alu_src_imm,
    input  [2:0]  alu_op,
    input         is_lsr,
    input         is_branch_cond,
    input  [3:0]  condition,
    input         flag_n,
    input         flag_z,
    input         flag_c,
    input         flag_v,
    output [31:0] alu_result,
    output [31:0] alu_b,
    output [31:0] shift_result,
    output        alu_n,
    output        alu_z,
    output        alu_c,
    output        alu_v,
    output        cond_taken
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
