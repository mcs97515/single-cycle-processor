// Write Back stage. Structural only: instances and wires.
//
// What: picks the value written to the destination register.
// Why: different instructions write different things, such as the ALU
// result, loaded memory data, an immediate, a shift result or the flags.
// How: steer_wb selects the value from the instruction type that decode
// reports. error_flags drives err_f: 2'b01 on HALT, 2'b10 on divide by zero.

module wb_stage (
    input  [31:0] alu_result,    // ALU result
    input  [31:0] mem_data,      // data read (LOAD, POP)
    input  [31:0] imm,           // decode's immediate
    input  [31:0] op1_data,      // read port 1
    input  [31:0] op2_data,      // read port 2, Rd for MOVT
    input  [31:0] shift_result,  // LSL/LSR result
    input         flag_n,        // N, for MOVF
    input         flag_z,        // Z, for MOVF
    input         flag_c,        // C, for MOVF
    input         flag_v,        // V, for MOVF
    input         flag_s,        // S, for MOVF
    input         is_load,       // LOAD
    input         is_pop,        // POP
    input         pop_empty,     // POP on an empty stack: Rd = 0
    input         is_mov,        // MOV #imm
    input         is_movt,       // MOVT
    input         is_mov_reg,    // MOV register
    input         is_movf,       // MOVF
    input         is_clr,        // CLR
    input         is_set,        // SET
    input         is_lsl,        // LSL
    input         is_lsr,        // LSR
    input         halt_f,        // real HALT
    input         div_error,     // a divide by zero happened
    output [31:0] write_data,    // value written to Rd
    output [1:0]  err_f          // 00 running, 01 HALT, 10 error
);

    steer_wb u_steer_wb (
        .alu_result   (alu_result),
        .mem_data     (mem_data),
        .imm          (imm),
        .op1_data     (op1_data),
        .op2_data     (op2_data),
        .shift_result (shift_result),
        .flag_n       (flag_n),
        .flag_z       (flag_z),
        .flag_c       (flag_c),
        .flag_v       (flag_v),
        .flag_s       (flag_s),
        .is_load      (is_load),
        .is_pop       (is_pop),
        .pop_empty    (pop_empty),
        .is_mov       (is_mov),
        .is_movt      (is_movt),
        .is_mov_reg   (is_mov_reg),
        .is_movf      (is_movf),
        .is_clr       (is_clr),
        .is_set       (is_set),
        .is_lsl       (is_lsl),
        .is_lsr       (is_lsr),
        .write_data   (write_data)
    );

    error_flags u_error_flags (
        .halt_f    (halt_f),
        .div_error (div_error),
        .err_f     (err_f)
    );

endmodule
