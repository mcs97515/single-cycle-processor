`timescale 1ns/1ns
module steer_branch_tb;
    reg clk = 0;
    reg rst = 1;
    reg clk_en = 1;
    reg is_branch = 0;
    reg [31:0] imm = 32'h0;

    wire [31:0] pc, pc_in;
    wire [31:0] branch_target;
    wire branching;

    program_counter u_pc          (.clk(clk), .rst(rst), .clk_en(clk_en), .pc_in(pc_in), .pc_out(pc));
    steer_branch    u_steer_branch (.pc(pc), .imm(imm), .is_branch(is_branch), .branch_target(branch_target), .branching(branching));
    steer_pc        u_steer_pc    (.pc(pc), .branch_target(branch_target), .branching(branching), .pc_in(pc_in));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("steer_branch_dump.vcd");
        $dumpvars(0, steer_branch_tb);

        // -- Integration: steer_branch -> steer_pc -> program_counter --

        @(posedge clk); #1 rst = 0;
        #1;
        if (pc !== 32'h0) $display("FAIL: expected pc=0 after reset, got %h", pc);
        else $display("PASS: pc=0 after reset");

        // -- Combinational checks, with pc now at a known value (0) --

        // is_branch=0: branching and branch_target must be forced to 0,
        // even with a nonzero imm sitting on the input. Catches the
        // "forgot to assign the else-branch" latch bug from earlier drafts.
        is_branch = 0; imm = 32'h999; #1;
        if (branching !== 1'b0) $display("FAIL: expected branching=0 when is_branch=0, got %b", branching);
        else $display("PASS: branching=0 when is_branch=0");
        if (branch_target !== 32'h0) $display("FAIL: expected branch_target=0 when is_branch=0, got %h", branch_target);
        else $display("PASS: branch_target=0 when is_branch=0 (imm ignored)");

        // is_branch=1: branch_target = pc + imm, computed purely combinationally.
        // pc is 0 here, so branch_target should land exactly on imm.
        is_branch = 1; imm = 32'h10; #1;
        if (branching !== 1'b1) $display("FAIL: expected branching=1 when is_branch=1, got %b", branching);
        else $display("PASS: branching=1 when is_branch=1");
        if (branch_target !== 32'h10) $display("FAIL: expected branch_target=pc+imm=10 (pc=0), got %h", branch_target);
        else $display("PASS: branch_target=pc+imm=10 (pc=0) when is_branch=1");

        is_branch = 0; imm = 32'h0;
        #1;

        @(posedge clk); #1;
        if (pc !== 32'h4) $display("FAIL: expected pc=4, got %h", pc);
        else $display("PASS: pc=4 (sequential +4, is_branch=0)");

        @(posedge clk); #1;
        if (pc !== 32'h8) $display("FAIL: expected pc=8, got %h", pc);
        else $display("PASS: pc=8 (sequential +4, is_branch=0)");

        // Branch: pc is currently 8, target 0x400 -> imm = 0x400 - 8 = 0x3F8
        is_branch = 1;
        imm = 32'h3F8;
        #1;
        if (branch_target !== 32'h400) $display("FAIL: expected branch_target=400 (pc=8 + imm=3F8), got %h", branch_target);
        else $display("PASS: branch_target=400 (pc=8 + imm=3F8)");

        @(posedge clk); #1;
        if (pc !== 32'h400) $display("FAIL: expected pc=400 after branch, got %h", pc);
        else $display("PASS: pc=400 (branch taken through steer_branch -> steer_pc)");

        // Resume sequential: is_branch drops, but leave imm nonzero to prove
        // branch_target/branching don't get stuck at the last branch's values.
        is_branch = 0;
        #1;
        if (branching !== 1'b0) $display("FAIL: expected branching=0 after is_branch deasserted, got %b", branching);
        else $display("PASS: branching=0 after is_branch deasserted (no stuck state)");
        if (branch_target !== 32'h0) $display("FAIL: expected branch_target=0 after is_branch deasserted, got %h", branch_target);
        else $display("PASS: branch_target=0 after is_branch deasserted (no stuck state)");

        @(posedge clk); #1;
        if (pc !== 32'h404) $display("FAIL: expected pc=404 resuming sequential, got %h", pc);
        else $display("PASS: pc=404 (resumed sequential after branch)");

        $finish;
    end
endmodule
