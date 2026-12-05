// Picks the value written back to the register file:
//   LOAD -> data read from memory
//   MOV  -> imm16 zero-extended (the class emulator masks MOV's immediate
//           to 16 bits; it is not sign-extended)
//   else -> ALU result

module steer_wb (
    input  [31:0] alu_result,
    input  [31:0] mem_data,
    input  [31:0] imm,
    input         is_load,
    input         is_mov,
    output [31:0] write_data
);

    wire [31:0] mov_value = {16'h0, imm[15:0]};
    wire [31:0] alu_or_mov;

    mux2 u_mov_mux (
        .in0 (alu_result),
        .in1 (mov_value),
        .sel (is_mov),
        .out (alu_or_mov)
    );

    mux2 u_load_mux (
        .in0 (alu_or_mov),
        .in1 (mem_data),
        .sel (is_load),
        .out (write_data)
    );

endmodule
