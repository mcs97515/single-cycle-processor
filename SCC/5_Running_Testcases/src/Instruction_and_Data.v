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
// On the rising edge of halt_f the whole memory is written to scc_out.txt,
// in the same format as the class reference model, so the SelfChecker and
// the group testbenches can read the results. Each line is one word, for
// example 0x00000420,0x69696969, and bytes never written show as 00. This
// block is for simulation only.

module Instruction_and_Data (
    input         clk_mem,           // writes on the rising edge
    input         halt_f,            // rising edge writes scc_out.txt
    input         inst_mem_en,       // instruction ports enable (0: they read 0)
    input  [31:0] inst_mem_addr_v,   // PC
    input  [31:0] inst_mem2_addr_v,  // PC+4 (prefetch port)
    input  [31:0] data_mem_addr_v,   // LOAD/STOR/PUSH/POP address
    input         data_mem_rd_en,    // data read enable (LOAD, POP)
    input         data_mem_wr_en,    // data write enable (STOR, PUSH)
    input  [31:0] data_mem_out_v,    // data to write
    output [31:0] inst_mem_v,        // word at PC
    output [31:0] inst_mem2_v,       // word at PC+4
    output [31:0] data_mem_in_v      // data read at data_mem_addr_v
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

    // Memory dump on HALT, in the class reference model's format.
    integer fd, i;
    reg [7:0] b0, b1, b2, b3;

    always @(posedge halt_f) begin
        fd = $fopen("scc_out.txt", "w");
        $fwrite(fd, "Address,Value\n");
        for (i = 0; i < 32'h0000ffff; i = i + 4) begin
            b0 = (mem[i]     === 8'hxx) ? 8'h00 : mem[i];
            b1 = (mem[i + 1] === 8'hxx) ? 8'h00 : mem[i + 1];
            b2 = (mem[i + 2] === 8'hxx) ? 8'h00 : mem[i + 2];
            b3 = (mem[i + 3] === 8'hxx) ? 8'h00 : mem[i + 3];
            $fwrite(fd, "0x%h,0x%2h%2h%2h%2h\n", i, b0, b1, b2, b3);
        end
        $fclose(fd);
    end

endmodule
