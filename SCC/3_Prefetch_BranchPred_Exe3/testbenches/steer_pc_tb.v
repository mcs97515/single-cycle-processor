`timescale 1ns/1ns
module steer_pc_tb;
    reg clk = 0;
    reg rst = 1;
    reg clk_en = 1;
    reg branching = 0;
    reg [31:0] branch_target = 32'h0;
    wire [31:0] pc, pc_in;

    program_counter u_pc (.clk(clk), .rst(rst), .clk_en(clk_en), .pc_in(pc_in), .pc_out(pc));
    steer_pc u_pc_next (.pc(pc), .branch_target(branch_target), .branching(branching), .pc_in(pc_in));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("steer_pc_dump.vcd");
        $dumpvars(0, steer_pc_tb);

        @(posedge clk); #1 rst = 0;
        #1;
        if (pc !== 32'h0) $display("FAIL: expected pc=0 after reset, got %h", pc);
        else $display("PASS: pc=0 after reset");

        @(posedge clk); #1;
        if (pc !== 32'h4) $display("FAIL: expected pc=4, got %h", pc);
        else $display("PASS: pc=4 (sequential +4)");

        @(posedge clk); #1;
        if (pc !== 32'h8) $display("FAIL: expected pc=8, got %h", pc);
        else $display("PASS: pc=8 (sequential +4)");

        branching = 1;
        branch_target = 32'h400;
        @(posedge clk); #1;
        if (pc !== 32'h400) $display("FAIL: expected pc=400 after branch, got %h", pc);
        else $display("PASS: pc=400 (branch taken)");

        branching = 0;
        @(posedge clk); #1;
        if (pc !== 32'h404) $display("FAIL: expected pc=404 resuming sequential, got %h", pc);
        else $display("PASS: pc=404 (resumed sequential after branch)");

        $finish;
    end
endmodule
