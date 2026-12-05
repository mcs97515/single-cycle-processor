`timescale 1ns/1ns
module register_file_tb;
    reg clk = 0;
    reg rst = 1;
    reg reg_write_en = 0;
    reg [3:0] dest_reg = 0;
    reg [3:0] op1_reg = 0;
    reg [3:0] op2_reg = 0;
    reg [31:0] write_data = 0;

    wire [31:0] op1_data;
    wire [31:0] op2_data;

    register_file dut (
        .clk          (clk),
        .rst          (rst),
        .reg_write_en (reg_write_en),
        .dest_reg     (dest_reg),
        .op1_reg      (op1_reg),
        .op2_reg      (op2_reg),
        .write_data   (write_data),
        .op1_data     (op1_data),
        .op2_data     (op2_data)
    );

    always #5 clk = ~clk;

    task check;
        input [255:0] name;
        input [31:0] actual;
        input [31:0] expected;
        begin
            if (actual !== expected)
                $display("FAIL: %0s expected %h got %h", name, expected, actual);
            else
                $display("PASS: %0s = %h", name, actual);
        end
    endtask

    initial begin
        $dumpfile("register_file_dump.vcd");
        $dumpvars(0, register_file_tb);

        // -- reset clears every register, including R14/XZR --
        $display("-- after reset --");
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        op1_reg = 4'd3; op2_reg = 4'd14; #1;
        check("R3 after reset", op1_data, 32'h0);
        check("R14/XZR after reset", op2_data, 32'h0);

        // -- basic write then read back (op1 port) --
        $display("-- write R3, read via op1 --");
        dest_reg = 4'd3; write_data = 32'hCAFEBABE; reg_write_en = 1;
        @(posedge clk); #1;
        reg_write_en = 0;
        op1_reg = 4'd3; #1;
        check("R3 after write", op1_data, 32'hCAFEBABE);

        // -- basic write then read back (op2 port) --
        $display("-- write R5, read via op2 --");
        dest_reg = 4'd5; write_data = 32'hDEADBEEF; reg_write_en = 1;
        @(posedge clk); #1;
        reg_write_en = 0;
        op2_reg = 4'd5; #1;
        check("R5 after write (op2 port)", op2_data, 32'hDEADBEEF);

        // -- both read ports pointed at the same register --
        $display("-- op1 and op2 both reading R3 --");
        op1_reg = 4'd3; op2_reg = 4'd3; #1;
        check("R3 via op1 (shared read)", op1_data, 32'hCAFEBABE);
        check("R3 via op2 (shared read)", op2_data, 32'hCAFEBABE);

        // -- write to R14 (XZR) must be dropped --
        $display("-- write attempt to R14/XZR is dropped --");
        dest_reg = 4'd14; write_data = 32'hFFFFFFFF; reg_write_en = 1;
        @(posedge clk); #1;
        reg_write_en = 0;
        op1_reg = 4'd14; #1;
        check("R14/XZR write attempt blocked", op1_data, 32'h0);

        // -- reg_write_en=0 means a write does not land --
        $display("-- reg_write_en=0 blocks the write --");
        dest_reg = 4'd7; write_data = 32'h12345678; reg_write_en = 0;
        @(posedge clk); #1;
        op1_reg = 4'd7; #1;
        check("R7 unwritten (write_en=0)", op1_data, 32'h0);

        // -- R15 behaves as an ordinary register (not aliased to PC here) --
        $display("-- R15 is an ordinary register for now --");
        dest_reg = 4'd15; write_data = 32'h00000404; reg_write_en = 1;
        @(posedge clk); #1;
        reg_write_en = 0;
        op1_reg = 4'd15; #1;
        check("R15 after write", op1_data, 32'h00000404);

        $finish;
    end
endmodule
