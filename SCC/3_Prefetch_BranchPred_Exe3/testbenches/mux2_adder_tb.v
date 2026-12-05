`timescale 1ns/1ns
module mux2_adder_tb;

    integer pass_count = 0;
    integer fail_count = 0;

    task check32;
        input [255:0] name;
        input [31:0] got;
        input [31:0] exp;
        begin
            if (got !== exp) begin
                fail_count = fail_count + 1;
                $display("FAIL %0s: got=%h exp=%h", name, got, exp);
            end else begin
                pass_count = pass_count + 1;
                $display("PASS %0s", name);
            end
        end
    endtask

    reg [31:0] a, b, in0, in1;
    reg sel;
    wire [31:0] sum, out;

    adder #(.WIDTH(32)) u_adder (.a(a), .b(b), .sum(sum));
    mux2  #(.WIDTH(32)) u_mux2  (.in0(in0), .in1(in1), .sel(sel), .out(out));

    initial begin
        $dumpfile("mux2_adder_dump.vcd");
        $dumpvars(0, mux2_adder_tb);

        a = 32'h00000000; b = 32'h00000000; #1;
        check32("adder zero+zero sum", sum, 32'h00000000);

        a = 32'h00000004; b = 32'h00000004; #1;
        check32("adder 4+4 sum", sum, 32'h00000008);

        a = 32'hFFFFFFFF; b = 32'h00000001; #1;
        check32("adder wrap sum", sum, 32'h00000000);

        a = 32'h7FFFFFFF; b = 32'h00000001; #1;
        check32("adder signed-overflow sum", sum, 32'h80000000);

        a = 32'hFFFFFFFF; b = 32'hFFFFFFFF; #1;
        check32("adder max+max sum", sum, 32'hFFFFFFFE);

        in0 = 32'hAAAAAAAA; in1 = 32'h55555555;
        sel = 1'b0; #1;
        check32("mux2 sel=0", out, in0);
        sel = 1'b1; #1;
        check32("mux2 sel=1", out, in1);

        in0 = 32'h00000000; in1 = 32'hFFFFFFFF;
        sel = 1'b0; #1;
        check32("mux2 sel=0 alt data", out, in0);
        sel = 1'b1; #1;
        check32("mux2 sel=1 alt data", out, in1);

        $display("---");
        $display("%0d passed, %0d failed", pass_count, fail_count);
        if (fail_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED");

        $finish;
    end

endmodule
