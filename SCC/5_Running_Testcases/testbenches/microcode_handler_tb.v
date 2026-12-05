`timescale 1ns/1ns
// microcode_handler unit test: the microcode sequencer on its own, with its
// decode/branch inputs driven directly (no ROM, no datapath).
//   - IDLE: no stall; a program HALT raises halt_f
//   - ENTRY on MUL/MULS: entry=1, stall=1 that same cycle; next cycle
//     running=1, micro-PC = the right vector for all 4 forms, Rd latched
//   - RUN: micro-PC +4 per cycle; a micro B or taken B.cond jumps by imm
//   - a MUL word seen while running does NOT restart the sequence
//   - EXIT: HALT while running = micro-return (exit=1, stall=0, halt_f=0),
//     with no halt_f glitch on the return edge, then back to IDLE
//   - halt_f comes only from the program's own word (prog_inst)
//   - clk_en = 0 freezes the sequencer
//   - ENTRY on DIV/DIVS: vectors 0x10, 0x14, 0x18, 0x1C
//   - flag_block is high on the entry cycle only
//   - divide by zero: no entry, stall and flag_block high, div_error set on
//     the edge and held after the divisor changes, cleared by reset
//   - MUL by zero and a divide-by-zero pattern while running start nothing
module microcode_handler_tb;
    reg clk = 0, rst = 1, clk_en = 1;
    reg is_mul = 0, is_div = 0, set_flags = 0, is_alu_imm = 0, is_halt = 0, is_branch_uncond = 0, cond_taken = 0;
    reg [3:0]  dest_reg = 4'h0;
    reg [31:0] imm = 32'h0;
    reg [31:0] divisor = 32'h5;            // nonzero unless a test sets it
    reg [31:0] prog_inst = 32'h22000001;   // program word: ADD (not HALT) by default
    wire running, entry, exit, stall, halt_f, div_zero, div_error, flag_block;
    wire [31:0] upc;
    wire [3:0]  saved_rd;

    microcode_handler dut (
        .clk(clk), .rst(rst), .clk_en(clk_en),
        .is_mul(is_mul), .is_div(is_div), .set_flags(set_flags), .is_alu_imm(is_alu_imm),
        .dest_reg(dest_reg), .divisor(divisor), .is_halt(is_halt), .prog_inst(prog_inst), .is_branch_uncond(is_branch_uncond),
        .cond_taken(cond_taken), .imm(imm),
        .running(running), .entry(entry), .exit(exit), .upc(upc),
        .saved_rd(saved_rd), .stall(stall), .div_zero(div_zero), .div_error(div_error),
        .flag_block(flag_block), .halt_f(halt_f)
    );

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

    task tick;  begin @(posedge clk); #1; end  endtask

    // drive a MUL/MULS for one cycle, check ENTRY, then check the vector
    task start_mul;
        input s; input immform; input [3:0] rd; input [31:0] exp_vec;
        begin
            is_mul = 1; set_flags = s; is_alu_imm = immform; dest_reg = rd; #1;
            check("entry", entry, 1'b1);
            check("stall on entry cycle", stall, 1'b1);
            tick;
            is_mul = 0; set_flags = 0; is_alu_imm = 0; dest_reg = 4'h0; #1;
            check("running", running, 1'b1);
            check("vector", upc, exp_vec);
            check("saved Rd", saved_rd, rd);
            check("stall while running", stall, 1'b1);
        end
    endtask

    // drive a DIV/DIVS (nonzero divisor) for one cycle, check ENTRY and the vector
    task start_div;
        input s; input immform; input [3:0] rd; input [31:0] exp_vec;
        begin
            is_div = 1; set_flags = s; is_alu_imm = immform; dest_reg = rd; divisor = 32'h7; #1;
            check("entry", entry, 1'b1);
            check("no div_zero", div_zero, 1'b0);
            check("flag_block on entry cycle", flag_block, 1'b1);
            tick;
            is_div = 0; set_flags = 0; is_alu_imm = 0; dest_reg = 4'h0; #1;
            check("running", running, 1'b1);
            check("vector", upc, exp_vec);
            check("saved Rd", saved_rd, rd);
            check("no flag_block while running", flag_block, 1'b0);
        end
    endtask

    // HALT while running: micro-return
    task micro_return;
        begin
            is_halt = 1; prog_inst = 32'h60402000; #1;   // ROM word is HALT, program word is the MUL
            check("exit", exit, 1'b1);
            check("stall drops on exit (PC advances)", stall, 1'b0);
            check("micro HALT is not a real halt", halt_f, 1'b0);
            @(posedge clk); #1;
            // just after the edge: running has dropped, but the decoded word
            // is still the microcode HALT -- halt_f must stay low here
            check("no halt_f glitch after return", halt_f, 1'b0);
            is_halt = 0; prog_inst = 32'h22000001; #1;
            check("back to idle", running, 1'b0);
        end
    endtask

    initial begin
        $dumpfile("microcode_handler_dump.vcd");
        $dumpvars(0, microcode_handler_tb);

        tick; rst = 0; #1;

        $display("-- IDLE --");
        check("not running", running, 1'b0);
        check("no stall", stall, 1'b0);
        is_halt = 1; prog_inst = 32'hD0000000; #1;
        check("program HALT -> halt_f", halt_f, 1'b1);
        check("program HALT is not exit", exit, 1'b0);
        is_halt = 0; prog_inst = 32'h22000001; #1;
        check("no HALT -> no halt_f", halt_f, 1'b0);

        $display("-- MUL reg: vector 0x00, then run --");
        start_mul(1'b0, 1'b0, 4'h2, 32'h00);
        tick; check("upc + 4", upc, 32'h04);
        tick; check("upc + 4", upc, 32'h08);
        is_branch_uncond = 1; imm = 32'h00000010; tick; is_branch_uncond = 0;
        check("micro B: upc + imm", upc, 32'h18);
        cond_taken = 1; imm = 32'hFFFFFFF8; tick; cond_taken = 0;
        check("taken micro B.cond: upc - 8", upc, 32'h10);
        tick; check("not-taken -> upc + 4", upc, 32'h14);
        is_mul = 1; tick; is_mul = 0;
        check("MUL while running: no re-entry", upc, 32'h18);
        check("saved Rd kept", saved_rd, 4'h2);
        micro_return;

        $display("-- MUL imm: vector 0x04 --");
        start_mul(1'b0, 1'b1, 4'h5, 32'h04);
        micro_return;
        $display("-- MULS reg: vector 0x08 --");
        start_mul(1'b1, 1'b0, 4'h7, 32'h08);
        micro_return;
        $display("-- MULS imm: vector 0x0C --");
        start_mul(1'b1, 1'b1, 4'hC, 32'h0C);

        $display("-- clk_en = 0 freezes the sequencer --");
        clk_en = 0; tick; tick;
        check("upc held", upc, 32'h0C);
        check("still running", running, 1'b1);
        clk_en = 1; tick;
        check("upc resumes", upc, 32'h10);
        micro_return;

        $display("-- DIV reg: vector 0x10 --");
        start_div(1'b0, 1'b0, 4'h3, 32'h10);
        is_div = 1; divisor = 32'h0; #1;
        check("divide-by-zero pattern while running: no div_zero", div_zero, 1'b0);
        is_div = 0; divisor = 32'h5; #1;
        micro_return;
        $display("-- DIV imm: vector 0x14 --");
        start_div(1'b0, 1'b1, 4'h4, 32'h14);
        micro_return;
        $display("-- DIVS reg: vector 0x18 --");
        start_div(1'b1, 1'b0, 4'h6, 32'h18);
        micro_return;
        $display("-- DIVS imm: vector 0x1C --");
        start_div(1'b1, 1'b1, 4'h8, 32'h1C);
        micro_return;

        $display("-- MUL by zero is a normal multiply --");
        is_mul = 1; divisor = 32'h0; #1;
        check("MUL by 0: entry", entry, 1'b1);
        check("MUL by 0: no div_zero", div_zero, 1'b0);
        tick; is_mul = 0; divisor = 32'h5; #1;
        micro_return;

        $display("-- divide by zero --");
        is_div = 1; divisor = 32'h0; dest_reg = 4'h5; #1;
        check("div_zero", div_zero, 1'b1);
        check("no entry", entry, 1'b0);
        check("stall (PC held)", stall, 1'b1);
        check("flag_block", flag_block, 1'b1);
        check("div_error not yet set", div_error, 1'b0);
        tick;
        check("div_error set on the edge", div_error, 1'b1);
        check("routine did not start", running, 1'b0);
        is_div = 0; divisor = 32'h5; #1;
        check("div_zero held by div_error", div_zero, 1'b1);
        check("still stalled", stall, 1'b1);
        tick; tick;
        check("div_error held", div_error, 1'b1);
        rst = 1; tick; rst = 0; #1;
        check("reset clears div_error", div_error, 1'b0);
        check("reset: no stall", stall, 1'b0);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
