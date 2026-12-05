`timescale 1ns/1ns
// flags_register unit test: reset clears NZCV; flags latch only on a clock
// edge with set_flags=1 AND clk_en=1; otherwise they hold.
module flags_register_tb;
    reg clk = 0, rst = 1, clk_en = 1, set_flags = 0;
    reg [3:0] nzcv_in = 4'b0000;
    wire n, z, c, v;

    flags_register dut (
        .clk(clk), .rst(rst), .clk_en(clk_en), .set_flags(set_flags),
        .n_in(nzcv_in[3]), .z_in(nzcv_in[2]), .c_in(nzcv_in[1]), .v_in(nzcv_in[0]),
        .n(n), .z(z), .c(c), .v(v)
    );

    always #5 clk = ~clk;

    integer passes = 0, fails = 0;
    task check;
        input [255:0] name;
        input [3:0] expected;
        begin
            if ({n, z, c, v} !== expected) begin
                $display("FAIL: %0s expected NZCV=%b got %b", name, expected, {n, z, c, v});
                fails = fails + 1;
            end else begin
                $display("PASS: %0s NZCV=%b", name, {n, z, c, v});
                passes = passes + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("flags_register_dump.vcd");
        $dumpvars(0, flags_register_tb);

        // reset wins even with set_flags high
        set_flags = 1; nzcv_in = 4'b1111;
        @(posedge clk); #1;
        check("reset clears", 4'b0000);
        rst = 0;

        // latch on set_flags & clk_en
        nzcv_in = 4'b1010;
        @(posedge clk); #1;
        check("latch 1010", 4'b1010);

        // not latched before the edge (registered, not combinational)
        nzcv_in = 4'b0101; #1;
        check("no change before edge", 4'b1010);
        @(posedge clk); #1;
        check("latch 0101 on edge", 4'b0101);

        // set_flags = 0: hold
        set_flags = 0; nzcv_in = 4'b1111;
        @(posedge clk); #1;
        check("hold when set_flags=0", 4'b0101);

        // clk_en = 0: hold even with set_flags = 1
        set_flags = 1; clk_en = 0;
        repeat (2) @(posedge clk); #1;
        check("hold when clk_en=0", 4'b0101);

        // re-enable: latch
        clk_en = 1;
        @(posedge clk); #1;
        check("latch after clk_en=1", 4'b1111);

        // reset again
        rst = 1;
        @(posedge clk); #1;
        check("reset clears again", 4'b0000);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
