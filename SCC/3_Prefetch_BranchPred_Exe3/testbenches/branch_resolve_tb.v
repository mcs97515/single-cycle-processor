`timescale 1ns/1ns
// branch_resolve unit test: all 16 condition codes against 7 NZCV patterns
// (112 cases), plus is_branch_cond gating. Expected outcomes were written by
// hand from the class emulator's condition rules (see branch_resolve.v), one
// 16-bit vector per flag pattern: bit i = expected result for condition i.
module branch_resolve_tb;
    reg        is_branch_cond = 1;
    reg  [3:0] condition = 4'hF;   // != first tested value, so always @(*) sees an event at t=0
    reg        n = 0, z = 0, c = 0, v = 0;
    wire       cond_taken;

    branch_resolve dut (
        .is_branch_cond (is_branch_cond),
        .condition      (condition),
        .n(n), .z(z), .c(c), .v(v),
        .cond_taken     (cond_taken)
    );

    integer passes = 0, fails = 0;
    integer i;

    task run;
        input [3:0]  nzcv;
        input [15:0] expected;
        begin
            {n, z, c, v} = nzcv;
            for (i = 0; i < 16; i = i + 1) begin
                condition = i; #1;
                if (cond_taken !== expected[i]) begin
                    $display("FAIL: NZCV=%b cond=%b expected %b got %b", nzcv, condition, expected[i], cond_taken);
                    fails = fails + 1;
                end else
                    passes = passes + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("branch_resolve_dump.vcd");
        $dumpvars(0, branch_resolve_tb);

        //   conds (bit 0 -> 15): EQ NE HS LO MI PL VS VC HI LS GE LT GT LE AL NV
        run(4'b0000, 16'hD6AA);   // no flags
        run(4'b0100, 16'hE6A9);   // Z
        run(4'b0010, 16'hD5A6);   // C
        run(4'b1000, 16'hEA9A);   // N
        run(4'b0001, 16'hEA6A);   // V
        run(4'b1001, 16'hD65A);   // N, V
        run(4'b0110, 16'hE6A5);   // Z, C

        // not a B.cond: never taken, even for AL
        is_branch_cond = 0; condition = 4'b1110; #1;
        if (cond_taken !== 1'b0) begin
            $display("FAIL: cond_taken with is_branch_cond=0"); fails = fails + 1;
        end else passes = passes + 1;

        $display("%0d passed, %0d failed", passes, fails);
        if (fails == 0) $display("PASS: branch_resolve all conditions");
        $finish;
    end
endmodule
