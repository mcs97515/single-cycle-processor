// SCC: the single-cycle computer. Structural only: instances and wires.
//
// What: connects the six stages and the microcode ROM.
// Why: each stage lives in its own module (if_stage, id_stage, regs_stage,
// exe_stage, mem_stage, wb_stage), and the logic and state live in the
// modules inside them. This file only shows how the stages connect.
// How: one instruction passes through every stage in one clock.
//   IF    picks the next PC, including zero-cycle unconditional branches
//   ID    decodes the program word or a microcode word for MUL/MULS
//   REGS  register file and NZCV flags, each with a microcode scratchpad copy
//   EXE   ALU, shifter and the B.cond decision
//   MEM   gates the register and memory writes
//   WB    picks the value written back
// The microcode ROM is its own module at this level (CP4 handout). The
// memory model is outside this module, in scc_f26_top.

module scc (
    input clk,
    input clk_en,
    input rst,
    input [31:0] inst_mem_v,
    input [31:0] inst_mem2_v,        // second instruction port: word at PC+4 (prefetch)
    input [31:0] data_mem_in_v,
    output [1:0] err_f,
    output inst_mem_en,
    output [31:0] inst_mem_addr_v,
    output [31:0] inst_mem2_addr_v,  // PC+4
    output [31:0] data_mem_addr_v,
    output [31:0] data_mem_out_v,
    output data_mem_rd_en,
    output data_mem_wr_en,
    output halt_f
);

    // signals between the stages

    // ID outputs
    wire [31:0] imm_sext;
    wire [3:0]  id_dest_reg, id_op1_reg, rf_read2_reg, id_condition;
    wire        id_is_branch_cond, id_is_load, id_is_mov, id_is_movt, id_is_mov_reg;
    wire        id_is_movf, id_is_clr, id_is_set, id_is_lsl, id_is_lsr, id_is_savf;
    wire        id_reg_write_en, id_mem_write_en, id_alu_src_imm, id_set_flags;
    wire [2:0]  id_alu_op;

    // microcode handler (in ID) and ROM
    wire        ucode_running, ucode_entry, ucode_exit, ucode_stall;
    wire [31:0] ucode_upc, ucode_inst;
    wire [3:0]  ucode_saved_rd;

    // REGS outputs. Read port 2 is data_mem_out_v, the STOR data.
    wire [31:0] rf_op1_data;
    wire        flag_n, flag_z, flag_c, flag_v;

    // EXE outputs. The ALU result is data_mem_addr_v.
    wire [31:0] alu_b, shift_result;
    wire        alu_n, alu_z, alu_c, alu_v;
    wire        cond_taken;

    // MEM and WB outputs
    wire        wb_reg_write;
    wire [31:0] wb_data;

    if_stage u_if (
        .clk           (clk),
        .rst           (rst),
        .clk_en        (clk_en),
        .halt_f        (halt_f),
        .stall         (ucode_stall),
        .inst_mem_v    (inst_mem_v),
        .inst_mem2_v   (inst_mem2_v),
        .imm           (imm_sext),
        .cond_taken    (cond_taken),
        .inst_mem_en   (inst_mem_en),
        .pc            (inst_mem_addr_v),
        .prefetch_addr (inst_mem2_addr_v)
    );

    microcode_rom u_microcode_rom (
        .uaddr (ucode_upc),
        .uinst (ucode_inst)
    );

    id_stage u_id (
        .clk            (clk),
        .rst            (rst),
        .clk_en         (clk_en),
        .prog_inst      (inst_mem_v),
        .ucode_inst     (ucode_inst),
        .cond_taken     (cond_taken),
        .imm            (imm_sext),
        .dest_reg       (id_dest_reg),
        .op1_reg        (id_op1_reg),
        .read2_reg      (rf_read2_reg),
        .condition      (id_condition),
        .is_branch_cond (id_is_branch_cond),
        .is_load        (id_is_load),
        .is_mov         (id_is_mov),
        .is_movt        (id_is_movt),
        .is_mov_reg     (id_is_mov_reg),
        .is_movf        (id_is_movf),
        .is_clr         (id_is_clr),
        .is_set         (id_is_set),
        .is_lsl         (id_is_lsl),
        .is_lsr         (id_is_lsr),
        .is_savf        (id_is_savf),
        .reg_write_en   (id_reg_write_en),
        .mem_read_en    (data_mem_rd_en),    // straight to the memory port
        .mem_write_en   (id_mem_write_en),
        .alu_src_imm    (id_alu_src_imm),
        .set_flags      (id_set_flags),
        .alu_op         (id_alu_op),
        .running        (ucode_running),
        .entry          (ucode_entry),
        .exit           (ucode_exit),
        .upc            (ucode_upc),
        .saved_rd       (ucode_saved_rd),
        .stall          (ucode_stall),
        .halt_f         (halt_f)
    );

    regs_stage u_regs (
        .clk       (clk),
        .rst       (rst),
        .clk_en    (clk_en),
        .running   (ucode_running),
        .entry     (ucode_entry),
        .exit      (ucode_exit),
        .saved_rd  (ucode_saved_rd),
        .op1_reg   (id_op1_reg),
        .read2_reg (rf_read2_reg),
        .dest_reg  (id_dest_reg),
        .reg_write (wb_reg_write),
        .wb_data   (wb_data),
        .alu_b     (alu_b),
        .set_flags (id_set_flags),
        .n_in      (alu_n),
        .z_in      (alu_z),
        .c_in      (alu_c),
        .v_in      (alu_v),
        .savf      (id_is_savf),
        .op1_data  (rf_op1_data),
        .op2_data  (data_mem_out_v),        // also the STOR data to memory
        .flag_n    (flag_n),
        .flag_z    (flag_z),
        .flag_c    (flag_c),
        .flag_v    (flag_v)
    );

    exe_stage u_exe (
        .op1_data       (rf_op1_data),
        .op2_data       (data_mem_out_v),
        .imm            (imm_sext),
        .alu_src_imm    (id_alu_src_imm),
        .alu_op         (id_alu_op),
        .is_lsr         (id_is_lsr),
        .is_branch_cond (id_is_branch_cond),
        .condition      (id_condition),
        .flag_n         (flag_n),
        .flag_z         (flag_z),
        .flag_c         (flag_c),
        .flag_v         (flag_v),
        .alu_result     (data_mem_addr_v),  // also the data memory address
        .alu_b          (alu_b),
        .shift_result   (shift_result),
        .alu_n          (alu_n),
        .alu_z          (alu_z),
        .alu_c          (alu_c),
        .alu_v          (alu_v),
        .cond_taken     (cond_taken)
    );

    mem_stage u_mem (
        .clk_en       (clk_en),
        .reg_write_en (id_reg_write_en),
        .mem_write_en (id_mem_write_en),
        .running      (ucode_running),
        .reg_write    (wb_reg_write),
        .mem_write    (data_mem_wr_en)
    );

    wb_stage u_wb (
        .alu_result   (data_mem_addr_v),
        .mem_data     (data_mem_in_v),
        .imm          (imm_sext),
        .op1_data     (rf_op1_data),
        .op2_data     (data_mem_out_v),
        .shift_result (shift_result),
        .flag_n       (flag_n),
        .flag_z       (flag_z),
        .flag_c       (flag_c),
        .flag_v       (flag_v),
        .is_load      (id_is_load),
        .is_mov       (id_is_mov),
        .is_movt      (id_is_movt),
        .is_mov_reg   (id_is_mov_reg),
        .is_movf      (id_is_movf),
        .is_clr       (id_is_clr),
        .is_set       (id_is_set),
        .is_lsl       (id_is_lsl),
        .is_lsr       (id_is_lsr),
        .write_data   (wb_data),
        .err_f        (err_f)
    );

endmodule
