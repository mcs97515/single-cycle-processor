// Write Back stage. Structural only: instances and wires.
//
// What: picks the value written to the destination register.
// Why: different instructions write different things, such as the ALU
// result, loaded memory data, an immediate, a shift result or the flags.
// How: steer_wb selects the value from the instruction type that decode
// reports. error_flags drives err_f, which has no error conditions yet.

module wb_stage (
    input  [31:0] alu_result,
    input  [31:0] mem_data,
    input  [31:0] imm,
    input  [31:0] op1_data,
    input  [31:0] op2_data,
    input  [31:0] shift_result,
    input         flag_n,
    input         flag_z,
    input         flag_c,
    input         flag_v,
    input         is_load,
    input         is_mov,
    input         is_movt,
    input         is_mov_reg,
    input         is_movf,
    input         is_clr,
    input         is_set,
    input         is_lsl,
    input         is_lsr,
    output [31:0] write_data,
    output [1:0]  err_f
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
        .is_load      (is_load),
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
        .err_f (err_f)
    );

endmodule
