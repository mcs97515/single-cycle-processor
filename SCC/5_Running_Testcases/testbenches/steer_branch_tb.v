`timescale 1ns/1ns
// steer_branch unit + integration test (CP3 interface).
// steer_branch picks between the IF-predicted unconditional target
// (predict_taken/predict_target) and the EXE-resolved conditional target
// (cond_taken -> pc + imm), then drives steer_pc -> program_counter.
module steer_branch_tb;
    reg clk = 0;
    reg rst = 1;
    reg clk_en = 1;
    reg cond_taken = 0;
    reg is_br = 0;
    reg [31:0] br_base = 32'h0;
    reg predict_taken = 0;
    reg [31:0] predict_target = 32'h0;
    reg [31:0] imm = 32'h0;

    wire [31:0] pc, pc_in;
    wire [31:0] branch_target;
    wire branching;

    program_counter u_pc (.clk(clk), .rst(rst), .clk_en(clk_en), .pc_in(pc_in), .pc_out(pc));
    steer_branch u_steer_branch (
        .pc(pc), .imm(imm), .cond_taken(cond_taken),
        .is_br(is_br), .br_base(br_base),
        .predict_taken(predict_taken), .predict_target(predict_target),
        .branch_target(branch_target), .branching(branching)
    );
    steer_pc u_steer_pc (.pc(pc), .branch_target(branch_target), .branching(branching), .pc_in(pc_in));

    always #5 clk = ~clk;

    integer passes = 0, fails = 0;
    task check;
        input [255:0] name;
        input [31:0] actual;
        input [31:0] expected;
        begin
            if (actual !== expected) begin
                $display("FAIL: %0s expected %h got %h", name, expected, actual);
                fails = fails + 1;
            end else begin
                $display("PASS: %0s = %h", name, actual);
                passes = passes + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("steer_branch_dump.vcd");
        $dumpvars(0, steer_branch_tb);

        @(posedge clk); #1 rst = 0;
        #1;
        check("pc after reset", pc, 32'h0);

        // -- combinational, pc = 0 --
        // neither source: no redirect, target forced to 0 (no latch)
        imm = 32'h999; predict_target = 32'h777; #1;
        check("none: branching", branching, 1'b0);
        check("none: branch_target", branch_target, 32'h0);

        // conditional taken: pc + imm
        cond_taken = 1; #1;
        check("cond: branching", branching, 1'b1);
        check("cond: target = pc+imm", branch_target, 32'h999);
        cond_taken = 0;

        // predicted: uses predict_target, NOT pc + imm
        predict_taken = 1; #1;
        check("predict: branching", branching, 1'b1);
        check("predict: target = predict_target", branch_target, 32'h777);

        // both: a taken B.cond in the current slot beats a look-ahead B
        cond_taken = 1; #1;
        check("both: B.cond priority", branch_target, 32'h999);
        cond_taken = 0;

        // BR: Rd + imm, NOT pc + imm, and it beats a look-ahead B
        is_br = 1; br_base = 32'h1000; imm = 32'hFFFFFFFC; #1;
        check("br: branching", branching, 1'b1);
        check("br: target = Rd+imm", branch_target, 32'hFFC);
        predict_taken = 0; #1;
        check("br alone: target = Rd+imm", branch_target, 32'hFFC);
        is_br = 0; imm = 32'h999; #1;

        // -- integration through steer_pc + program_counter --
        @(posedge clk); #1;
        check("sequential pc", pc, 32'h4);

        imm = 32'h3FC; cond_taken = 1;          // 0x4 + 0x3FC = 0x400
        @(posedge clk); #1;
        check("cond branch -> 0x400", pc, 32'h400);
        cond_taken = 0;

        @(posedge clk); #1;
        check("sequential after cond", pc, 32'h404);

        predict_taken = 1; predict_target = 32'h40;
        @(posedge clk); #1;
        check("predicted branch -> 0x40", pc, 32'h40);
        predict_taken = 0;

        @(posedge clk); #1;
        check("sequential after predict", pc, 32'h44);

        is_br = 1; br_base = 32'h200; imm = 32'h8;  // R[d] + 8 = 0x208
        @(posedge clk); #1;
        check("br -> 0x208", pc, 32'h208);
        is_br = 0;

        @(posedge clk); #1;
        check("sequential after br", pc, 32'h20C);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
