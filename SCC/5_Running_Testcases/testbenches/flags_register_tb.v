`timescale 1ns/1ns
// flags_register unit test (CP4: program flags + microcode scratchpad flags).
//   - reset clears both sets
//   - bank 0: set_flags writes the PROGRAM flags; outputs show them
//   - bank 1: set_flags writes the SCRATCHPAD flags; outputs show them; the
//     program flags are untouched (microcode can't disturb the program)
//   - SAVF writes the PROGRAM flags from bits [3:0], in either bank
//     (how MULS publishes its flags from microcode)
//   - S: set by s_set (PUSH filled the stack), cleared by s_clr (POP),
//     loaded from bit 4 by a program SAVF but not by a microcode SAVF,
//     never changed by set_flags, and held by block and clk_en = 0
//   - block (the multiply's ENTRY cycle) and clk_en = 0 stop every write
//   - flags are registered: no change before the clock edge
module flags_register_tb;
    reg clk = 0, rst = 1, clk_en = 1, bank = 0, block = 0, set_flags = 0, savf = 0;
    reg s_set = 0, s_clr = 0;
    reg  [3:0]  nzcv_in = 4'b0000;
    reg  [31:0] savf_data = 32'h0;
    wire n, z, c, v, s;

    flags_register dut (
        .clk(clk), .rst(rst), .clk_en(clk_en), .bank(bank), .block(block),
        .set_flags(set_flags),
        .n_in(nzcv_in[3]), .z_in(nzcv_in[2]), .c_in(nzcv_in[1]), .v_in(nzcv_in[0]),
        .savf(savf), .savf_data(savf_data), .s_set(s_set), .s_clr(s_clr), .s(s),
        .n(n), .z(z), .c(c), .v(v)
    );

    always #5 clk = ~clk;

    wire [3:0] prog   = {dut.pn, dut.pz, dut.pc, dut.pv};
    wire [3:0] scratchpad = {dut.sn, dut.sz, dut.sc, dut.sv};

    integer passes = 0, fails = 0;
    task check;
        input [255:0] name;
        input [3:0] actual;
        input [3:0] expected;
        begin
            if (actual !== expected) begin
                $display("FAIL: %0s expected %b got %b", name, expected, actual);
                fails = fails + 1;
            end else begin
                $display("PASS: %0s = %b", name, actual);
                passes = passes + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("flags_register_dump.vcd");
        $dumpvars(0, flags_register_tb);

        set_flags = 1; nzcv_in = 4'b1111;
        @(posedge clk); #1;
        check("reset clears program flags", prog, 4'b0000);
        check("reset clears scratchpad flags", scratchpad, 4'b0000);
        check("reset clears S", s, 1'b0);
        rst = 0;

        $display("-- bank 0: program flags --");
        nzcv_in = 4'b1010; #1;
        check("no change before edge", prog, 4'b0000);
        @(posedge clk); #1;
        check("program flags latched", prog, 4'b1010);
        check("outputs show program", {n, z, c, v}, 4'b1010);
        check("scratchpad untouched", scratchpad, 4'b0000);

        $display("-- bank 1: scratchpad flags --");
        bank = 1; nzcv_in = 4'b0101;
        @(posedge clk); #1;
        check("scratchpad flags latched", scratchpad, 4'b0101);
        check("outputs show scratchpad", {n, z, c, v}, 4'b0101);
        check("program flags untouched", prog, 4'b1010);

        $display("-- SAVF writes program flags, even in bank 1 --");
        set_flags = 0; savf = 1; savf_data = 32'hFFFFFFF6;    // bits [3:0] = 0110
        @(posedge clk); #1;
        check("program flags = savf[3:0]", prog, 4'b0110);
        check("scratchpad untouched by SAVF", scratchpad, 4'b0101);
        check("microcode SAVF leaves S (bit 4 was 1)", s, 1'b0);
        bank = 0; #1;
        check("outputs show program", {n, z, c, v}, 4'b0110);

        $display("-- block stops every write --");
        block = 1; savf_data = 32'h0000000F;
        @(posedge clk); #1;
        check("SAVF blocked", prog, 4'b0110);
        savf = 0; set_flags = 1; nzcv_in = 4'b1111;
        @(posedge clk); #1;
        check("set_flags blocked", prog, 4'b0110);
        block = 0;

        $display("-- clk_en = 0 stops every write --");
        clk_en = 0;
        @(posedge clk); #1;
        check("hold when clk_en=0", prog, 4'b0110);
        clk_en = 1;
        @(posedge clk); #1;
        check("latch after clk_en=1", prog, 4'b1111);

        $display("-- set_flags = 0: hold --");
        set_flags = 0; nzcv_in = 4'b0000;
        @(posedge clk); #1;
        check("hold when set_flags=0", prog, 4'b1111);

        $display("-- S flag --");
        s_set = 1; @(posedge clk); #1; s_set = 0;
        check("s_set sets S", s, 1'b1);
        check("NZCV untouched by s_set", prog, 4'b1111);
        set_flags = 1; nzcv_in = 4'b0000; @(posedge clk); #1; set_flags = 0;
        check("set_flags leaves S", s, 1'b1);
        block = 1; s_clr = 1; @(posedge clk); #1; block = 0;
        check("block holds S", s, 1'b1);
        clk_en = 0; @(posedge clk); #1; clk_en = 1;
        check("clk_en=0 holds S", s, 1'b1);
        @(posedge clk); #1; s_clr = 0;
        check("s_clr clears S", s, 1'b0);
        bank = 0; savf = 1; savf_data = 32'h00000010; @(posedge clk); #1;
        check("program SAVF loads S from bit 4", s, 1'b1);
        savf_data = 32'h0000000F; @(posedge clk); #1; savf = 0;
        check("program SAVF clears S from bit 4", s, 1'b0);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
