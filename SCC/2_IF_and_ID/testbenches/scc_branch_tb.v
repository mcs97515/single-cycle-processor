`timescale 1ns/1ns
module scc_branch_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;
    reg [31:0] inst_mem_v = 32'h0;
    reg [31:0] data_mem_in_v = 32'h0;

    wire [1:0] err_f;
    wire inst_mem_en;
    wire [31:0] inst_mem_addr_v;
    wire [31:0] data_mem_addr_v;
    wire [31:0] data_mem_out_v;
    wire data_mem_rd_en, data_mem_wr_en, halt_f;

    scc dut (
        .clk(clk), .clk_en(clk_en), .rst(rst),
        .inst_mem_v(inst_mem_v), .data_mem_in_v(data_mem_in_v),
        .err_f(err_f), .inst_mem_en(inst_mem_en),
        .inst_mem_addr_v(inst_mem_addr_v),
        .data_mem_addr_v(data_mem_addr_v),
        .data_mem_out_v(data_mem_out_v),
        .data_mem_rd_en(data_mem_rd_en), .data_mem_wr_en(data_mem_wr_en),
        .halt_f(halt_f)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("scc_branch_dump.vcd");
        $dumpvars(0, scc_branch_tb);

        // Non-branch instruction word: 1LD (bits[31:30]) != 2'b11, so
        // is_branch=0 and fetch just goes sequential.
        inst_mem_v = 32'h0;

        @(posedge clk); #1 rst = 0;
        #1;
        if (inst_mem_addr_v !== 32'h0) $display("FAIL: expected inst_mem_addr_v=0 after reset, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=0 after reset");

        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'h4) $display("FAIL: expected inst_mem_addr_v=4, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=4 (sequential fetch, non-branch instruction)");

        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'h8) $display("FAIL: expected inst_mem_addr_v=8, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=8 (sequential fetch, non-branch instruction)");

        // Memory now returns a SYS/BRANCH-class instruction word for the
        // instruction at address 0x8: 1LD=2'b11 (bits[31:30]), 16-bit
        // immediate = 0x03F8 in bits[15:0]. CP2's decode stub only checks
        // 1LD==2'b11, so the specific B/BR/B.cond sub-encoding doesn't
        // matter yet -- this exercises is_branch -> steer_branch ->
        // steer_pc -> program_counter end to end through scc.v's real wiring.
        // Expected target = pc (0x8) + imm (0x3F8) = 0x400.
        inst_mem_v = 32'hC00003F8;
        #1;

        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'h400) $display("FAIL: expected inst_mem_addr_v=400 after branch, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=400 (branch taken through scc.v's IF wiring)");

        // Memory now returns a non-branch word for the fetch at 0x400 --
        // confirm fetch resumes sequentially instead of re-branching or
        // getting stuck.
        inst_mem_v = 32'h0;
        #1;

        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'h404) $display("FAIL: expected inst_mem_addr_v=404 resuming sequential, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=404 (resumed sequential fetch after branch)");

        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'h408) $display("FAIL: expected inst_mem_addr_v=408, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=408 (sequential fetch continues)");

        // Backward branch: imm=16'hFBFC = -1028 signed. This is the actual
        // regression test for imm_sext -- if scc.v ever went back to
        // zero-extending instead of sign-extending, this target would come
        // out wildly wrong instead of going backward.
        // Expected target = pc (0x408) + imm (-1028) = 0x4.
        inst_mem_v = 32'hC000FBFC;
        #1;

        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'h4) $display("FAIL: expected inst_mem_addr_v=4 after backward branch, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=4 (backward branch, negative imm correctly sign-extended)");

        inst_mem_v = 32'h0;
        #1;

        @(posedge clk); #1;
        if (inst_mem_addr_v !== 32'h8) $display("FAIL: expected inst_mem_addr_v=8 resuming sequential, got %h", inst_mem_addr_v);
        else $display("PASS: inst_mem_addr_v=8 (resumed sequential fetch after backward branch)");

        $finish;
    end
endmodule
