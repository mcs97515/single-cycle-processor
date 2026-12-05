// ALU B input select (EXE stage).
//
// What: picks the ALU's second operand.
// Why: ALU immediate instructions and the LOAD/STOR address use the
// immediate. ALU register instructions use a register.
// How: a mux picks decode's sign-extended immediate when alu_src_imm is 1,
// otherwise register read port 2.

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
