module memory (
    input clk_mem,
    input halt_f,
    input inst_mem_en,
    input [31:0] inst_mem_addr_v,
    input [31:0] data_mem_addr_v,
    input data_mem_rd_en,
    input data_mem_wr_en,
    input [31:0] data_mem_out_v,
    output [31:0] inst_mem_v,
    output [31:0] data_mem_in_v
);

    // $readmemh, memory array, read/write behavior, halt dump: CP2 (owner: Kai)
    assign inst_mem_v = 32'h0;
    assign data_mem_in_v = 32'h0;

endmodule
