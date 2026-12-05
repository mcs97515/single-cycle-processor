// MAIN FILE - SCC MODULE
//
// STRUCTURAL ONLY: this file just instantiates and wires submodules -- no
// always blocks, no assigns (CP2 feedback). Any new logic or state goes in
// its own module under src/.
//
// Single-cycle datapath, CP3:
//   IF : program_counter, fetch_enable, branch_predict (prefetches PC+4 on
//        the second instruction port; an unconditional B there is skipped
//        with zero cycles), steer_branch, steer_pc
//   ID : decode, steer_rf_read2, register_file
//   EXE: steer_alu_b, alu, flags_register, branch_resolve (B.cond vs NZCV)
//   MEM: data-memory ports driven straight from the ALU result / read port 2
//   WB : steer_wb, commit_gate (all writes gated by clk_en)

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
    output [31:0] inst_mem2_addr_v,  // = PC+4
    output [31:0] data_mem_addr_v,
    output [31:0] data_mem_out_v,
    output data_mem_rd_en,
    output data_mem_wr_en,
    output halt_f
);

    // ---------------- Instruction Fetch ----------------

    wire        pc_en;
    wire [31:0] steer_pc_out;
    wire [31:0] branch_target;
    wire        branching;
    wire        predict_taken;
    wire [31:0] predict_target;
    wire        cond_taken;
    wire [31:0] imm_sext;

    fetch_enable u_fetch_enable (
        .rst         (rst),
        .clk_en      (clk_en),
        .halt_f      (halt_f),
        .inst_mem_en (inst_mem_en),
        .pc_en       (pc_en)
    );

    branch_predict u_branch_predict (
        .pc               (inst_mem_addr_v),
        .instruction      (inst_mem_v),
        .next_instruction (inst_mem2_v),
        .prefetch_addr    (inst_mem2_addr_v),
        .predict_taken    (predict_taken),
        .predict_target   (predict_target)
    );

    steer_branch u_steer_branch (
        .pc             (inst_mem_addr_v),
        .imm            (imm_sext),
        .cond_taken     (cond_taken),
        .predict_taken  (predict_taken),
        .predict_target (predict_target),
        .branch_target  (branch_target),
        .branching      (branching)
    );

    steer_pc u_steer_pc (
        .pc            (inst_mem_addr_v),
        .branch_target (branch_target),
        .branching     (branching),
        .pc_in         (steer_pc_out)
    );

    program_counter u_program_counter (
        .clk    (clk),
        .rst    (rst),
        .clk_en (pc_en),
        .pc_in  (steer_pc_out),
        .pc_out (inst_mem_addr_v)
    );

    // ---------------- Instruction Decode ----------------

    wire [3:0] id_dest_reg;
    wire [3:0] id_op1_reg;
    wire [3:0] id_op2_reg;
    wire [3:0] id_condition;
    wire       id_is_branch;
    wire       id_is_branch_uncond;
    wire       id_is_branch_cond;
    wire       id_is_load;
    wire       id_is_store;
    wire       id_is_alu_reg;
    wire       id_is_alu_imm;
    wire       id_is_mov;
    wire       id_reg_write_en;
    wire       id_mem_write_en;
    wire       id_alu_src_imm;
    wire       id_set_flags;
    wire [2:0] id_alu_op;

    decode u_decode (
        .instruction      (inst_mem_v),
        .imm              (imm_sext),
        .dest_reg         (id_dest_reg),
        .op1_reg          (id_op1_reg),
        .op2_reg          (id_op2_reg),
        .condition        (id_condition),
        .is_branch        (id_is_branch),
        .is_branch_uncond (id_is_branch_uncond),
        .is_branch_cond   (id_is_branch_cond),
        .is_halt          (halt_f),
        .is_load          (id_is_load),
        .is_store         (id_is_store),
        .is_alu_reg       (id_is_alu_reg),
        .is_alu_imm       (id_is_alu_imm),
        .is_mov           (id_is_mov),
        .reg_write_en     (id_reg_write_en),
        .mem_read_en      (data_mem_rd_en),     // straight to the memory port
        .mem_write_en     (id_mem_write_en),
        .alu_src_imm      (id_alu_src_imm),
        .set_flags        (id_set_flags),
        .alu_op           (id_alu_op)
    );

    // -- Register File --
    // Read port 2 reads dest_reg for STOR (its data source), op2_reg otherwise.

    wire [3:0]  rf_read2_reg;
    wire [31:0] rf_op1_data;
    wire [31:0] wb_data;
    wire        wb_reg_write;

    steer_rf_read2 u_steer_rf_read2 (
        .op2_reg   (id_op2_reg),
        .dest_reg  (id_dest_reg),
        .is_store  (id_is_store),
        .read2_reg (rf_read2_reg)
    );

    register_file u_register_file (
        .clk          (clk),
        .rst          (rst),
        .reg_write_en (wb_reg_write),
        .dest_reg     (id_dest_reg),
        .op1_reg      (id_op1_reg),
        .op2_reg      (rf_read2_reg),
        .write_data   (wb_data),
        .op1_data     (rf_op1_data),
        .op2_data     (data_mem_out_v)      // = STOR source data when is_store
    );

    // ---------------- Execute ----------------

    wire [31:0] alu_b;
    wire        alu_n, alu_z, alu_c, alu_v;
    wire        flag_n, flag_z, flag_c, flag_v;

    steer_alu_b u_steer_alu_b (
        .op2_data    (data_mem_out_v),
        .imm         (imm_sext),
        .alu_src_imm (id_alu_src_imm),
        .alu_b       (alu_b)
    );

    alu u_alu (
        .a      (rf_op1_data),
        .b      (alu_b),
        .alu_op (id_alu_op),
        .result (data_mem_addr_v),   // ALU result doubles as the data-memory address
        .n      (alu_n),
        .z      (alu_z),
        .c      (alu_c),
        .v      (alu_v)
    );

    flags_register u_flags_register (
        .clk       (clk),
        .rst       (rst),
        .clk_en    (clk_en),
        .set_flags (id_set_flags),
        .n_in      (alu_n),
        .z_in      (alu_z),
        .c_in      (alu_c),
        .v_in      (alu_v),
        .n         (flag_n),
        .z         (flag_z),
        .c         (flag_c),
        .v         (flag_v)
    );

    branch_resolve u_branch_resolve (
        .is_branch_cond (id_is_branch_cond),
        .condition      (id_condition),
        .n              (flag_n),
        .z              (flag_z),
        .c              (flag_c),
        .v              (flag_v),
        .cond_taken     (cond_taken)
    );

    // ---------------- Memory + Writeback ----------------
    // The data-memory ports need no glue: data_mem_addr_v IS the ALU result
    // net (decode forces ADD + imm for LOAD/STOR), data_mem_out_v IS register
    // read port 2 (the STOR source), and data_mem_rd_en IS decode's
    // mem_read_en. Only the write enable is gated (commit_gate).

    commit_gate u_commit_gate (
        .clk_en       (clk_en),
        .reg_write_en (id_reg_write_en),
        .mem_write_en (id_mem_write_en),
        .reg_write    (wb_reg_write),
        .mem_write    (data_mem_wr_en)
    );

    steer_wb u_steer_wb (
        .alu_result (data_mem_addr_v),
        .mem_data   (data_mem_in_v),
        .imm        (imm_sext),
        .is_load    (id_is_load),
        .is_mov     (id_is_mov),
        .write_data (wb_data)
    );

    error_flags u_error_flags (
        .err_f (err_f)
    );

endmodule
