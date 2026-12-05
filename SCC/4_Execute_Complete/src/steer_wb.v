// Write back select (WB stage).
//
// What: picks the value written to the destination register.
// Why: each instruction type writes a different value.
// How: the instruction type from decode chooses one of these:
//   LOAD        data read from memory
//   SET         0xFFFFFFFF
//   CLR         0
//   LSL, LSR    the shifter result
//   MOVT        the immediate in the high half, Rd's low half kept. Rd
//               arrives on read port 2.
//   MOV #imm    the 16-bit immediate, zero-extended, as in the class emulator
//   MOV Rd, Rs  the Rs value from read port 1
//   MOVF        the flags in bits 3-0 (N, Z, C, V), all other bits 0
//   otherwise   the ALU result
// Only one of these types is active at a time, so the order of the checks
// does not change the result. Multiply results do not come through here.
// The multiply handler writes Rd and R12 directly (steer_rf_ports).

module steer_wb (
    input      [31:0] alu_result,
    input      [31:0] mem_data,
    input      [31:0] imm,
    input      [31:0] op1_data,          // read port 1
    input      [31:0] op2_data,          // read port 2, Rd for MOVT
    input      [31:0] shift_result,
    input             flag_n,
    input             flag_z,
    input             flag_c,
    input             flag_v,
    input             is_load,
    input             is_mov,
    input             is_movt,
    input             is_mov_reg,
    input             is_movf,
    input             is_clr,
    input             is_set,
    input             is_lsl,
    input             is_lsr,
    output reg [31:0] write_data
);

    always @(*) begin
        if (is_load)
            write_data = mem_data;
        else if (is_set)
            write_data = 32'hFFFFFFFF;
        else if (is_clr)
            write_data = 32'h0;
        else if (is_lsl | is_lsr)
            write_data = shift_result;
        else if (is_movt)
            write_data = {imm[15:0], op2_data[15:0]};
        else if (is_mov)
            write_data = {16'h0, imm[15:0]};
        else if (is_mov_reg)
            write_data = op1_data;
        else if (is_movf)
            write_data = {28'h0, flag_n, flag_z, flag_c, flag_v};
        else
            write_data = alu_result;
    end

endmodule
