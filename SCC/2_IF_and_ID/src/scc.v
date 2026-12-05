// MAIN FILE - SCC MODULE

module scc (
    input clk,
    input clk_en,
    input rst,
    input [31:0] inst_mem_v,
    input [31:0] data_mem_in_v,
    output reg [1:0] err_f,
    output inst_mem_en,
    output [31:0] inst_mem_addr_v,
    output reg [31:0] data_mem_addr_v,
    output reg [31:0] data_mem_out_v,
    output reg data_mem_rd_en,
    output reg data_mem_wr_en,
    output halt_f
);

    // IF / ID / EXE / MEM / WB land here CP2-CP4 (owners: Uche, Aidan, Michael)
    // IF + ID (decode + register file) are wired below as of CP2. EXE/MEM/WB
    // are still CP3/CP4 work; the always block below still stubs everything
    // downstream of decode (data_mem_*/err_f). No ALU exists yet, so
    // register_file's write_data is tied to a placeholder for now -- see
    // note at its instantiation below.

    always @(posedge clk) begin
        if (rst) begin
            err_f           <= 2'b00;
            data_mem_addr_v <= 32'h0;
            data_mem_out_v  <= 32'h0;
            data_mem_rd_en  <= 1'b0;
            data_mem_wr_en  <= 1'b0;
        end else begin
            err_f           <= 2'b00;
            data_mem_addr_v <= 32'h0;
            data_mem_out_v  <= 32'h0;
            data_mem_rd_en  <= 1'b0;
            data_mem_wr_en  <= 1'b0;
        end
    end

    // -- Instruction Fetch --

    wire [31:0] steer_pc_out;
    wire [31:0] branch_target;
    wire [31:0] imm_sext;
    wire        branching;
    wire        is_branch;

    assign inst_mem_en = ~rst;

    steer_branch u_steer_branch (
        .pc            (inst_mem_addr_v),
        .imm           (imm_sext),
        .is_branch     (is_branch),
        .branch_target (branch_target),
        .branching     (branching)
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
        .clk_en (clk_en),
        .pc_in  (steer_pc_out),
        .pc_out (inst_mem_addr_v)
    );

    // -- Instruction Decode --

    wire [3:0] id_dest_reg;
    wire [3:0] id_op1_reg;
    wire [3:0] id_op2_reg;
    wire [3:0] id_condition;
    wire       id_is_branch_uncond;
    wire       id_is_branch_cond;
    wire       id_is_load;
    wire       id_is_store;
    wire       id_is_alu_reg;
    wire       id_is_alu_imm;
    wire       id_reg_write_en;
    wire       id_mem_read_en;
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
        .is_branch        (is_branch),
        .is_branch_uncond (id_is_branch_uncond),
        .is_branch_cond   (id_is_branch_cond),
        .is_halt          (halt_f),
        .is_load          (id_is_load),
        .is_store         (id_is_store),
        .is_alu_reg       (id_is_alu_reg),
        .is_alu_imm       (id_is_alu_imm),
        .reg_write_en     (id_reg_write_en),
        .mem_read_en      (id_mem_read_en),
        .mem_write_en     (id_mem_write_en),
        .alu_src_imm      (id_alu_src_imm),
        .set_flags        (id_set_flags),
        .alu_op           (id_alu_op)
    );

    // -- Register File --
    // reg_write_en/dest_reg/op1_reg/op2_reg come straight from decode.
    // write_data has nothing real to drive it yet -- there's no ALU/EXE
    // stage this checkpoint ("no execution has to happen" per the CP2
    // handout) -- so it's tied to a placeholder 0 for now. Swapping in the
    // real ALU result is CP3/CP4 work once EXE exists.

    wire [31:0] rf_op1_data;
    wire [31:0] rf_op2_data;

    register_file u_register_file (
        .clk          (clk),
        .rst          (rst),
        .reg_write_en (id_reg_write_en),
        .dest_reg     (id_dest_reg),
        .op1_reg      (id_op1_reg),
        .op2_reg      (id_op2_reg),
        .write_data   (32'h0),
        .op1_data     (rf_op1_data),
        .op2_data     (rf_op2_data)
    );

endmodule
