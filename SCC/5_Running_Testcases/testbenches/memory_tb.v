`timescale 1ns/1ns
module memory_tb;
    reg clk_mem = 0;
    reg halt_f = 0;
    reg inst_mem_en = 0;
    reg [31:0] inst_mem_addr_v = 32'h0;
    reg [31:0] inst_mem2_addr_v = 32'h0;
    reg [31:0] data_mem_addr_v = 32'h0;
    reg data_mem_rd_en = 0;
    reg data_mem_wr_en = 0;
    reg [31:0] data_mem_out_v = 32'h0;

    wire [31:0] inst_mem_v;
    wire [31:0] inst_mem2_v;
    wire [31:0] data_mem_in_v;

    // test.mem holds: word0=DEADBEEF, word1=CAFEBABE, word2=12345678, word3=00000000
    Instruction_and_Data #(.MEM_FILE("test.mem")) dut (
        .clk_mem(clk_mem),
        .halt_f(halt_f),
        .inst_mem_en(inst_mem_en),
        .inst_mem_addr_v(inst_mem_addr_v),
        .inst_mem2_addr_v(inst_mem2_addr_v),
        .data_mem_addr_v(data_mem_addr_v),
        .data_mem_rd_en(data_mem_rd_en),
        .data_mem_wr_en(data_mem_wr_en),
        .data_mem_out_v(data_mem_out_v),
        .inst_mem_v(inst_mem_v),
        .inst_mem2_v(inst_mem2_v),
        .data_mem_in_v(data_mem_in_v)
    );

    always #5 clk_mem = ~clk_mem;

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
        $dumpfile("memory_dump.vcd");
        $dumpvars(0, memory_tb);

        // -- Instruction reads (combinational, gated by inst_mem_en) --
        $display("-- instruction reads --");
        inst_mem_en = 1;
        inst_mem_addr_v = 32'h0; #1;
        check("inst_mem_v @0x0", inst_mem_v, 32'hDEADBEEF);

        inst_mem_addr_v = 32'h4; #1;
        check("inst_mem_v @0x4", inst_mem_v, 32'hCAFEBABE);

        inst_mem_addr_v = 32'h8; #1;
        check("inst_mem_v @0x8", inst_mem_v, 32'h12345678);

        // second instruction port reads independently, in the same cycle
        inst_mem_addr_v = 32'h0; inst_mem2_addr_v = 32'h4; #1;
        check("both ports: inst_mem_v @0x0", inst_mem_v, 32'hDEADBEEF);
        check("both ports: inst_mem2_v @0x4", inst_mem2_v, 32'hCAFEBABE);

        // disabled -- output should be forced to 0 regardless of address
        inst_mem_en = 0; #1;
        check("inst_mem_v disabled", inst_mem_v, 32'h0);
        check("inst_mem2_v disabled", inst_mem2_v, 32'h0);
        inst_mem_en = 1;

        // -- Data reads (same underlying array -- unified memory) --
        $display("-- data reads --");
        data_mem_rd_en = 1;
        data_mem_addr_v = 32'h0; #1;
        check("data_mem_in_v @0x0", data_mem_in_v, 32'hDEADBEEF);

        data_mem_addr_v = 32'hC; #1;
        check("data_mem_in_v @0xC (untouched)", data_mem_in_v, 32'h00000000);

        data_mem_rd_en = 0; #1;
        check("data_mem_in_v disabled", data_mem_in_v, 32'h0);
        data_mem_rd_en = 1;

        // -- Data write, then read back --
        $display("-- data write + read back --");
        data_mem_addr_v = 32'hC;
        data_mem_out_v = 32'hABCD1234;
        data_mem_wr_en = 1;
        @(posedge clk_mem); #1;
        data_mem_wr_en = 0;
        #1;
        check("data_mem_in_v @0xC after write", data_mem_in_v, 32'hABCD1234);

        // instruction side sees the same write too (unified memory)
        inst_mem_addr_v = 32'hC; #1;
        check("inst_mem_v @0xC after write", inst_mem_v, 32'hABCD1234);

        // a write that never gets a clock edge should NOT land
        $display("-- write without clock edge does not land --");
        data_mem_addr_v = 32'h4;
        data_mem_out_v = 32'hFFFFFFFF;
        data_mem_wr_en = 1;
        #1;  // no @(posedge clk_mem) here
        data_mem_wr_en = 0;
        #1;
        check("no unclocked write @0x4", data_mem_in_v, 32'hCAFEBABE);

        $finish;
    end
endmodule
