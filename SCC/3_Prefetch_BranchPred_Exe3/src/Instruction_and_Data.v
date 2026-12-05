// MAIN FILE - INSTRUCTION AND DATA MEMORY MODULE
//
// CP3: byte-addressed, big-endian -- same layout as the class reference
// memory model (Class-ISA-2026-Working/MemoryModule/Instruction_and_data.v),
// so it loads the assembler's output.mem format directly: "@xxxxxxxx" lines
// are BYTE addresses and each data line is four space-separated bytes,
// most-significant first. (CP2's version was 32-bit words, which can't
// read assembler output.)
//
// Second instruction read port (inst_mem2_*), CP3: IF prefetches the word
// at PC+4 through it so an unconditional B there can be skipped without
// ever being fetched as the current instruction (see branch_predict.v).
// Adding this port is allowed by the class for faster unconditional
// branching; it shares inst_mem_en with the main port.
//
// Reads are combinational (gated by inst_mem_en / data_mem_rd_en, 0 when
// disabled); writes are synchronous on clk_mem. All accesses are assumed
// word-aligned.
// Halt dump (SelfChecker-compatible output file): CP5 -- halt_f is
// intentionally unused here for now.

module Instruction_and_Data (
    input clk_mem,
    input halt_f,
    input inst_mem_en,
    input [31:0] inst_mem_addr_v,
    input [31:0] inst_mem2_addr_v,
    input [31:0] data_mem_addr_v,
    input data_mem_rd_en,
    input data_mem_wr_en,
    input [31:0] data_mem_out_v,
    output [31:0] inst_mem_v,
    output [31:0] inst_mem2_v,
    output [31:0] data_mem_in_v
);

    parameter MEM_FILE = "output.mem";
    reg [7:0] mem [0:65535];    // 64 KB, matches the class memory model

    initial $readmemh(MEM_FILE, mem);

    wire [15:0] ia = inst_mem_addr_v[15:0];
    wire [15:0] ia2 = inst_mem2_addr_v[15:0];
    wire [15:0] da = data_mem_addr_v[15:0];

    assign inst_mem_v    = inst_mem_en    ? {mem[ia], mem[ia + 16'd1], mem[ia + 16'd2], mem[ia + 16'd3]} : 32'h0;
    assign inst_mem2_v   = inst_mem_en    ? {mem[ia2], mem[ia2 + 16'd1], mem[ia2 + 16'd2], mem[ia2 + 16'd3]} : 32'h0;
    assign data_mem_in_v = data_mem_rd_en ? {mem[da], mem[da + 16'd1], mem[da + 16'd2], mem[da + 16'd3]} : 32'h0;

    always @(posedge clk_mem) begin
        if (data_mem_wr_en) begin
            mem[da]         <= data_mem_out_v[31:24];
            mem[da + 16'd1] <= data_mem_out_v[23:16];
            mem[da + 16'd2] <= data_mem_out_v[15:8];
            mem[da + 16'd3] <= data_mem_out_v[7:0];
        end
    end

endmodule
