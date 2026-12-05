// Picks the ALU's B operand: the sign-extended immediate (ALU-immediate ops,
// LOAD/STOR address offset) or register read port 2 (ALU-register ops).

module steer_alu_b (
    input  [31:0] op2_data,
    input  [31:0] imm,
    input         alu_src_imm,
    output [31:0] alu_b
);

    mux2 u_mux (
        .in0 (op2_data),
        .in1 (imm),
        .sel (alu_src_imm),
        .out (alu_b)
    );

endmodule
