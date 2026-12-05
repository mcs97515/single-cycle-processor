`timescale 1ns/1ns
module scc_if_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;
    reg [31:0] inst_mem_v = 32'h0;
    reg [31:0] inst_mem2_v = 32'h0;   // prefetch port (word at PC+4): non-branch unless a test sets it
    wire [31:0] inst_mem2_addr_v;
    reg [31:0] data_mem_in_v = 32'h0;

    wire [1:0] err_f;
    wire inst_mem_en;
    wire [31:0] inst_mem_addr_v;
    wire [31:0] data_mem_addr_v;
    wire [31:0] data_mem_out_v;
    wire data_mem_rd_en, data_mem_wr_en, halt_f;

    scc dut (
        .clk(clk), .clk_en(clk_en), .rst(rst),
        .inst_mem_v(inst_mem_v), .inst_mem2_v(inst_mem2_v), .data_mem_in_v(data_mem_in_v),
        .inst_mem2_addr_v(inst_mem2_addr_v),
        .err_f(err_f), .inst_mem_en(inst_mem_en),
        .inst_mem_addr_v(inst_mem_addr_v),
        .data_mem_addr_v(data_mem_addr_v),
        .data_mem_out_v(data_mem_out_v),
        .data_mem_rd_en(data_mem_rd_en), .data_mem_wr_en(data_mem_wr_en),
        .halt_f(halt_f)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("scc_if_dump.vcd");
        $dumpvars(0, scc_if_tb);

        // is_branch is stubbed to 0 inside scc.v for CP2 -- real branch
        // prediction is CP3 scope per the team schedule. This testbench only
        // covers the "simple fetches ... are working" part of CP2's deliverable:
        // does inst_mem_addr_v step by 4 every cycle, starting from 0 on reset?

        @(posedge clk); #1 rst = 0;
        #1;
        if (inst_mem_addr_v !== 32'h0) $display("FAIL: expected inst_mem_addr_v=0 after reset, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=0 after reset");
        if (inst_mem_en !== 1'b1) $display("FAIL: expected inst_mem_en=1 (fetch active) after reset, got %b", inst_mem_en);
        else $display("PASS: inst_mem_en=1 (fetch active) after reset");

        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'h4) $display("FAIL: expected inst_mem_addr_v=4, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=4 (sequential fetch)");

        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'h8) $display("FAIL: expected inst_mem_addr_v=8, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=8 (sequential fetch)");

        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'hC) $display("FAIL: expected inst_mem_addr_v=C, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=C (sequential fetch)");

        // clk_en gating: fetch should freeze, not advance, while clk_en is low.
        clk_en = 0;
        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'hC) $display("FAIL: expected inst_mem_addr_v to hold at C while clk_en=0, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v holds at C while clk_en=0");
        clk_en = 1;

        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'h10) $display("FAIL: expected inst_mem_addr_v=10 after clk_en resumes, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=10 (fetch resumed after clk_en)");

        $finish;
    end
endmodule
