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
//   MOVF        the flags in bits 4-0 (S, N, Z, C, V), all other bits 0
//   POP         data read from memory, or 0 when the stack is empty
//   otherwise   the ALU result
// Only one of these types is active at a time, so the order of the checks
// does not change the result. Multiply results do not come through here.
// The multiply handler writes Rd and R12 directly (steer_rf_ports).

module steer_wb (
    input      [31:0] alu_result,        // ALU result
    input      [31:0] mem_data,          // data read (LOAD, POP)
    input      [31:0] imm,               // decode's immediate
    input      [31:0] op1_data,          // read port 1
    input      [31:0] op2_data,          // read port 2, Rd for MOVT
    input      [31:0] shift_result,      // LSL/LSR result
    input             flag_n,            // N, for MOVF
    input             flag_z,            // Z, for MOVF
    input             flag_c,            // C, for MOVF
    input             flag_v,            // V, for MOVF
    input             flag_s,            // S, for MOVF
    input             is_load,           // LOAD
    input             is_pop,            // POP
    input             pop_empty,         // POP on an empty stack
    input             is_mov,            // MOV #imm
    input             is_movt,           // MOVT
    input             is_mov_reg,        // MOV register
    input             is_movf,           // MOVF
    input             is_clr,            // CLR
    input             is_set,            // SET
    input             is_lsl,            // LSL
    input             is_lsr,            // LSR
    output reg [31:0] write_data         // value written to Rd
);

    always @(*) begin
        if (is_load)
            write_data = mem_data;
        else if (is_pop)
            write_data = pop_empty ? 32'h0 : mem_data;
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
            write_data = {27'h0, flag_s, flag_n, flag_z, flag_c, flag_v};
        else
            write_data = alu_result;
    end

endmodule
