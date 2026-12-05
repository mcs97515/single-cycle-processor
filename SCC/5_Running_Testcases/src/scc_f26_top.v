// Top level. Structural only: instances and wires.
//
// What: the SCC and the instruction and data memory, connected.
// Why: this is the module the testbenches instantiate.
// How: the SCC drives the memory addresses and enables, and the memory
// returns the instruction words and load data. MEM_FILE is passed to the
// memory so each testbench can load its own program without editing this
// file. The default is the CP1 file name.

module scc_f26_top #(
    parameter MEM_FILE = "output.mem"
) (
    input clk,                   // clock
    input clk_en,                // clock enable: 0 pauses the core
    input rst,                   // synchronous reset
    output halt_f,               // real HALT reached
    output [1:0] err_f,          // 00 running, 01 HALT, 10 error
    output [31:0] inst_mem_v,    // word at PC
    output [31:0] data_mem_in_v  // data read
);

    wire inst_mem_en;
    wire [31:0] inst_mem_addr_v;
    wire [31:0] inst_mem2_addr_v;   // second instruction port, PC+4
    wire [31:0] inst_mem2_v;
    wire [31:0] data_mem_addr_v;
    wire [31:0] data_mem_out_v;
    wire data_mem_rd_en;
    wire data_mem_wr_en;

    scc u_scc (
        .clk             (clk),
        .clk_en          (clk_en),
        .rst             (rst),
        .inst_mem_v      (inst_mem_v),
        .inst_mem2_v     (inst_mem2_v),
        .data_mem_in_v   (data_mem_in_v),
        .err_f           (err_f),
        .inst_mem_en     (inst_mem_en),
        .inst_mem_addr_v (inst_mem_addr_v),
        .inst_mem2_addr_v(inst_mem2_addr_v),
        .data_mem_addr_v (data_mem_addr_v),
        .data_mem_out_v  (data_mem_out_v),
        .data_mem_rd_en  (data_mem_rd_en),
        .data_mem_wr_en  (data_mem_wr_en),
        .halt_f          (halt_f)
    );

    Instruction_and_Data #(.MEM_FILE(MEM_FILE)) u_memory (
        .clk_mem         (clk),
        .halt_f          (halt_f),
        .inst_mem_en     (inst_mem_en),
        .inst_mem_addr_v (inst_mem_addr_v),
        .inst_mem2_addr_v(inst_mem2_addr_v),
        .data_mem_addr_v (data_mem_addr_v),
        .data_mem_rd_en  (data_mem_rd_en),
        .data_mem_wr_en  (data_mem_wr_en),
        .data_mem_out_v  (data_mem_out_v),
        .inst_mem_v      (inst_mem_v),
        .inst_mem2_v     (inst_mem2_v),
        .data_mem_in_v   (data_mem_in_v)
    );

endmodule
