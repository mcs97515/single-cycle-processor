// MAIN FILE - INSTRUCTION AND DATA MEMORY MODULE

module Instruction_and_Data (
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

    // $readmemh, memory array, read/write behavior: CP2
    // halt dump (SelfChecker-compatible output file): CP4/CP5 -- not needed yet
    // yet, halt_f is intentionally unused here for now.

    parameter MEM_FILE = "output.mem";
    reg [31:0] mem [0:16383];   // 16K words. Matches the class emulator's default memory size.

    initial $readmemh(MEM_FILE, mem);

    // Addresses in are byte addresses, but every access is word-aligned.
    // (instructions are always 4 bytes; data accesses are assumed word-aligned too.

    assign inst_mem_v    = inst_mem_en    ? mem[inst_mem_addr_v[31:2]] : 32'h0;
    assign data_mem_in_v = data_mem_rd_en ? mem[data_mem_addr_v[31:2]] : 32'h0;

    always @(posedge clk_mem) begin
        if (data_mem_wr_en) begin
            mem[data_mem_addr_v[31:2]] <= data_mem_out_v;
        end
    end

endmodule
