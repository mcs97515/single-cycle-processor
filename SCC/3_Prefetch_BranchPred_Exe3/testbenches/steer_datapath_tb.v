`timescale 1ns/1ns
// Unit tests for the small CP3 datapath steering/glue modules:
//   steer_rf_read2 (read port 2 address: dest_reg for STOR, else op2_reg)
//   steer_alu_b    (ALU B operand: imm or read port 2)
//   steer_wb       (write-back: LOAD data > MOV zero-ext imm16 > ALU result)
//   commit_gate    (register/memory writes gated by clk_en)
//   fetch_enable   (inst_mem_en = ~rst; pc_en = clk_en & ~halt_f)
//   error_flags    (err_f tied to 0)
// All combinational, so each is driven exhaustively or with distinct values
// on every input, so a swapped mux leg shows up as a wrong value.
module steer_datapath_tb;
    integer passes = 0, fails = 0;
    integer i;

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

    // -- steer_rf_read2 --
    reg  [3:0] op2_reg = 4'h3, dest_reg = 4'hA;
    reg        is_store = 0;
    wire [3:0] read2_reg;
    steer_rf_read2 u_rf_read2 (.op2_reg(op2_reg), .dest_reg(dest_reg), .is_store(is_store), .read2_reg(read2_reg));

    // -- steer_alu_b --
    reg  [31:0] op2_data = 32'h11111111, imm = 32'hFFFF8000;
    reg         alu_src_imm = 0;
    wire [31:0] alu_b;
    steer_alu_b u_alu_b (.op2_data(op2_data), .imm(imm), .alu_src_imm(alu_src_imm), .alu_b(alu_b));

    // -- steer_wb --
    reg  [31:0] alu_result = 32'hA1A1A1A1, mem_data = 32'hD2D2D2D2;
    reg         is_load = 0, is_mov = 0;
    wire [31:0] write_data;
    steer_wb u_wb (.alu_result(alu_result), .mem_data(mem_data), .imm(imm),
                   .is_load(is_load), .is_mov(is_mov), .write_data(write_data));

    // -- commit_gate --
    reg  cg_clk_en = 0, cg_reg_we = 0, cg_mem_we = 0;
    wire cg_reg_write, cg_mem_write;
    commit_gate u_commit (.clk_en(cg_clk_en), .reg_write_en(cg_reg_we), .mem_write_en(cg_mem_we),
                          .reg_write(cg_reg_write), .mem_write(cg_mem_write));

    // -- fetch_enable --
    reg  fe_rst = 0, fe_clk_en = 0, fe_halt = 0;
    wire fe_inst_mem_en, fe_pc_en;
    fetch_enable u_fetch (.rst(fe_rst), .clk_en(fe_clk_en), .halt_f(fe_halt),
                          .inst_mem_en(fe_inst_mem_en), .pc_en(fe_pc_en));

    // -- error_flags --
    wire [1:0] err_f;
    error_flags u_err (.err_f(err_f));

    initial begin
        $dumpfile("steer_datapath_dump.vcd");
        $dumpvars(0, steer_datapath_tb);

        $display("-- steer_rf_read2 --");
        is_store = 0; #1; check("not store: op2_reg", read2_reg, 4'h3);
        is_store = 1; #1; check("store: dest_reg", read2_reg, 4'hA);

        $display("-- steer_alu_b --");
        alu_src_imm = 0; #1; check("reg form: op2_data", alu_b, 32'h11111111);
        alu_src_imm = 1; #1; check("imm form: sign-ext imm", alu_b, 32'hFFFF8000);

        $display("-- steer_wb --");
        is_load = 0; is_mov = 0; #1; check("ALU result", write_data, 32'hA1A1A1A1);
        is_load = 0; is_mov = 1; #1; check("MOV: imm16 zero-extended", write_data, 32'h00008000);
        is_load = 1; is_mov = 0; #1; check("LOAD: memory data", write_data, 32'hD2D2D2D2);
        is_load = 1; is_mov = 1; #1; check("LOAD beats MOV", write_data, 32'hD2D2D2D2);

        $display("-- commit_gate (all 8 combos) --");
        for (i = 0; i < 8; i = i + 1) begin
            {cg_clk_en, cg_reg_we, cg_mem_we} = i; #1;
            check("reg_write = clk_en & reg_we", cg_reg_write, {cg_clk_en & cg_reg_we});
            check("mem_write = clk_en & mem_we", cg_mem_write, {cg_clk_en & cg_mem_we});
        end

        $display("-- fetch_enable (all 8 combos) --");
        for (i = 0; i < 8; i = i + 1) begin
            {fe_rst, fe_clk_en, fe_halt} = i; #1;
            check("inst_mem_en = ~rst", fe_inst_mem_en, {~fe_rst});
            check("pc_en = clk_en & ~halt", fe_pc_en, {fe_clk_en & ~fe_halt});
        end

        $display("-- error_flags --");
        check("err_f = 0", err_f, 2'b00);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
