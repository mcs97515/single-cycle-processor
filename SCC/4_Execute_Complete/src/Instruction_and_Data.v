// Instruction and data memory (in scc_f26_top, outside the SCC).
//
// What: 64 KB of byte-addressed memory with two instruction read ports, one
// data read port and one data write port.
// Why: it uses the same layout as the class reference memory model, so it
// loads the class assembler's .mem output directly. The second instruction
// port lets IF read the word at PC+4 so a B there can be skipped (class
// approved, see branch_predict).
// How: the .mem file uses byte addresses (@xxxxxxxx lines) and four bytes
// per line, most significant first. A 32-bit word at address A is bytes A
// to A+3, big-endian. Writes happen on the rising edge of clk_mem. All
// accesses are word aligned.
// The reads are continuous assigns on purpose. They model a memory read
// with no clock, the same as the class model. An always block that reads
// this 64 KB array would make the simulator watch every byte of it, which
// makes compiling and simulating very slow. A disabled port reads 0.
// The halt dump for the SelfChecker comes in CP5, so halt_f is not used yet.

module Instruction_and_Data (
    input         clk_mem,
    input         halt_f,
    input         inst_mem_en,
    input  [31:0] inst_mem_addr_v,
    input  [31:0] inst_mem2_addr_v,
    input  [31:0] data_mem_addr_v,
    input         data_mem_rd_en,
    input         data_mem_wr_en,
    input  [31:0] data_mem_out_v,
    output [31:0] inst_mem_v,
    output [31:0] inst_mem2_v,
    output [31:0] data_mem_in_v
);

    parameter MEM_FILE = "output.mem";
    reg [7:0] mem [0:65535];    // 64 KB, the same size as the class memory model

    initial $readmemh(MEM_FILE, mem);

    wire [15:0] ia  = inst_mem_addr_v[15:0];    // byte addresses within the 64 KB
    wire [15:0] ia2 = inst_mem2_addr_v[15:0];
    wire [15:0] da  = data_mem_addr_v[15:0];

    assign inst_mem_v    = inst_mem_en    ? {mem[ia],  mem[ia + 16'd1],  mem[ia + 16'd2],  mem[ia + 16'd3]}  : 32'h0;
    assign inst_mem2_v   = inst_mem_en    ? {mem[ia2], mem[ia2 + 16'd1], mem[ia2 + 16'd2], mem[ia2 + 16'd3]} : 32'h0;
    assign data_mem_in_v = data_mem_rd_en ? {mem[da],  mem[da + 16'd1],  mem[da + 16'd2],  mem[da + 16'd3]}  : 32'h0;

    always @(posedge clk_mem) begin
        if (data_mem_wr_en) begin
            mem[da]         <= data_mem_out_v[31:24];
            mem[da + 16'd1] <= data_mem_out_v[23:16];
            mem[da + 16'd2] <= data_mem_out_v[15:8];
            mem[da + 16'd3] <= data_mem_out_v[7:0];
        end
    end

endmodule
