`timescale 1ns/1ns
// Unit tests for the small datapath steering/glue modules (CP4):
//   steer_rf_read2 (read port 2 address: Rd for STOR/MOVT/SAVF, else op2_reg)
//   steer_alu_b    (ALU B operand: imm or read port 2)
//   steer_wb       (write-back value: every source, LOAD's priority, POP)
//   shifter        (LSL/LSR, shift amount = imm[4:0])
//   steer_inst     (decode input: program word or microcode word)
//   steer_rf_ports (register-file ports: normal / microcode / ENTRY / EXIT /
//                   PUSH and POP writing R13 on port 2)
//   commit_gate    (writes gated by clk_en; no memory writes from microcode;
//                   no register write on a divide by zero)
//   fetch_enable   (inst_mem_en = ~rst; pc_en = clk_en & ~halt & ~stall)
//   error_flags    (err_f: 00 running, 01 HALT, 10 divide-by-zero error)
// All combinational. Inputs carry distinct values, so a swapped mux leg
// shows up as a wrong value; small enables are driven exhaustively.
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
    reg  [3:0] op2_reg, dest_reg;
    reg        use_dest;
    wire [3:0] read2_reg;
    steer_rf_read2 u_rf_read2 (.op2_reg(op2_reg), .dest_reg(dest_reg), .use_dest(use_dest), .read2_reg(read2_reg));

    // -- steer_alu_b --
    reg  [31:0] op2_data, imm;
    reg         alu_src_imm;
    wire [31:0] alu_b;
    steer_alu_b u_alu_b (.op2_data(op2_data), .imm(imm), .alu_src_imm(alu_src_imm), .alu_b(alu_b));

    // -- steer_wb --
    reg  [31:0] alu_result, mem_data, swb_op1, swb_op2, swb_shift, swb_imm;
    reg         is_load, is_mov, is_movt, is_mov_reg, is_movf, is_clr, is_set, is_lsl, is_lsr;
    reg         fn, fz, fc, fv, fs, swb_is_pop, swb_pop_empty;
    wire [31:0] write_data;
    steer_wb u_wb (.alu_result(alu_result), .mem_data(mem_data), .imm(swb_imm),
                   .op1_data(swb_op1), .op2_data(swb_op2), .shift_result(swb_shift),
                   .flag_n(fn), .flag_z(fz), .flag_c(fc), .flag_v(fv), .flag_s(fs),
                   .is_load(is_load), .is_pop(swb_is_pop), .pop_empty(swb_pop_empty), .is_mov(is_mov), .is_movt(is_movt),
                   .is_mov_reg(is_mov_reg), .is_movf(is_movf), .is_clr(is_clr),
                   .is_set(is_set), .is_lsl(is_lsl), .is_lsr(is_lsr),
                   .write_data(write_data));

    task wb_sel;   // one-hot select for steer_wb (all zero = ALU result)
        input [8:0] onehot;   // load mov movt mov_reg movf clr set lsl lsr
        begin
            {is_load, is_mov, is_movt, is_mov_reg, is_movf, is_clr, is_set, is_lsl, is_lsr} = onehot;
            #1;
        end
    endtask

    // -- shifter --
    reg  [31:0] sh_a, sh_imm;
    reg         sh_is_lsr;
    wire [31:0] sh_result;
    shifter u_shift (.a(sh_a), .imm(sh_imm), .is_lsr(sh_is_lsr), .result(sh_result));

    // -- steer_inst --
    reg  [31:0] prog_inst, ucode_inst;
    reg         si_running;
    wire [31:0] id_inst;
    steer_inst u_inst (.prog_inst(prog_inst), .ucode_inst(ucode_inst), .running(si_running), .instruction(id_inst));

    // -- steer_rf_ports --
    reg         p_clk_en, p_running, p_entry, p_exit, p_reg_write;
    reg  [3:0]  p_op1, p_rd2, p_dest, p_saved_rd;
    reg  [31:0] p_wb, p_rd1_data, p_rd2_data, p_alu_b, p_sp_next;
    reg         p_sp_write;
    wire [4:0]  p_rd1_addr, p_rd2_addr, p_wr1_addr, p_wr2_addr;
    wire        p_wr1_en, p_wr2_en;
    wire [31:0] p_wr1_data, p_wr2_data;
    steer_rf_ports u_ports (.clk_en(p_clk_en), .running(p_running), .entry(p_entry), .exit(p_exit),
        .op1_reg(p_op1), .read2_reg(p_rd2), .dest_reg(p_dest), .saved_rd(p_saved_rd),
        .reg_write(p_reg_write), .wb_data(p_wb), .rd1_data(p_rd1_data), .rd2_data(p_rd2_data),
        .alu_b(p_alu_b), .sp_write(p_sp_write), .sp_next(p_sp_next),
        .rd1_addr(p_rd1_addr), .rd2_addr(p_rd2_addr),
        .wr1_en(p_wr1_en), .wr1_addr(p_wr1_addr), .wr1_data(p_wr1_data),
        .wr2_en(p_wr2_en), .wr2_addr(p_wr2_addr), .wr2_data(p_wr2_data));

    // -- commit_gate --
    reg  cg_clk_en, cg_reg_we, cg_mem_we, cg_running, cg_div_zero;
    wire cg_reg_write, cg_mem_write;
    commit_gate u_commit (.clk_en(cg_clk_en), .reg_write_en(cg_reg_we), .mem_write_en(cg_mem_we),
                          .running(cg_running), .div_zero(cg_div_zero),
                          .reg_write(cg_reg_write), .mem_write(cg_mem_write));

    // -- fetch_enable --
    reg  fe_rst, fe_clk_en, fe_halt, fe_stall;
    wire fe_inst_mem_en, fe_pc_en;
    fetch_enable u_fetch (.rst(fe_rst), .clk_en(fe_clk_en), .halt_f(fe_halt), .stall(fe_stall),
                          .inst_mem_en(fe_inst_mem_en), .pc_en(fe_pc_en));

    // -- error_flags --
    reg        ef_halt, ef_div_error;
    wire [1:0] err_f;
    error_flags u_err (.halt_f(ef_halt), .div_error(ef_div_error), .err_f(err_f));

    initial begin
        $dumpfile("steer_datapath_dump.vcd");
        $dumpvars(0, steer_datapath_tb);

        // Inputs get their first values at time 1, not in their declarations.
        // An always @(*) block only runs after an input changes, so values
        // set at time 0 would leave its outputs at x until the next change.
        #1;
        op2_reg = 4'h3; dest_reg = 4'hA; use_dest = 0; op2_data = 32'h11111111; imm = 32'hFFFF8000;
        alu_src_imm = 0; alu_result = 32'hA1A1A1A1; mem_data = 32'hD2D2D2D2; swb_op1 = 32'hC3C3C3C3;
        swb_op2 = 32'h1234ABCD; swb_shift = 32'h5E5E5E5E; swb_imm = 32'hFFFFBEEF; is_load = 0;
        is_mov = 0; is_movt = 0; is_mov_reg = 0; is_movf = 0; is_clr = 0; is_set = 0; is_lsl = 0;
        is_lsr = 0; fn = 1; fz = 0; fc = 1; fv = 1; fs = 1; swb_is_pop = 0; swb_pop_empty = 0;
        p_sp_write = 0; p_sp_next = 32'hEEEE0005; sh_a = 32'h80000001; sh_imm = 32'd1;
        sh_is_lsr = 0; prog_inst = 32'h22000001; ucode_inst = 32'hC0000010; si_running = 0;
        p_clk_en = 1; p_running = 0; p_entry = 0; p_exit = 0; p_reg_write = 1; p_op1 = 4'h3;
        p_rd2 = 4'h5; p_dest = 4'h7; p_saved_rd = 4'h9; p_wb = 32'hAAAA0001;
        p_rd1_data = 32'hBBBB0002; p_rd2_data = 32'hCCCC0003; p_alu_b = 32'hDDDD0004; cg_clk_en = 0;
        cg_reg_we = 0; cg_mem_we = 0; cg_running = 0; cg_div_zero = 0; ef_halt = 0; ef_div_error = 0; fe_rst = 0; fe_clk_en = 0; fe_halt = 0;
        fe_stall = 0;

        $display("-- steer_rf_read2 --");
        use_dest = 0; #1; check("normal: op2_reg", read2_reg, 4'h3);
        use_dest = 1; #1; check("STOR/MOVT/SAVF: dest_reg", read2_reg, 4'hA);

        $display("-- steer_alu_b --");
        alu_src_imm = 0; #1; check("reg form: op2_data", alu_b, 32'h11111111);
        alu_src_imm = 1; #1; check("imm form: sign-ext imm", alu_b, 32'hFFFF8000);

        $display("-- steer_wb --");
        wb_sel(9'b000000000); check("ALU result", write_data, 32'hA1A1A1A1);
        wb_sel(9'b010000000); check("MOV: imm16 zero-extended", write_data, 32'h0000BEEF);
        wb_sel(9'b001000000); check("MOVT: {imm16, Rd low}", write_data, 32'hBEEFABCD);
        wb_sel(9'b000100000); check("MOV Rd,Rs: op1", write_data, 32'hC3C3C3C3);
        wb_sel(9'b000010000); check("MOVF: {S,N,Z,C,V}", write_data, 32'h0000001B);
        wb_sel(9'b000001000); check("CLR: 0", write_data, 32'h00000000);
        wb_sel(9'b000000100); check("SET: all ones", write_data, 32'hFFFFFFFF);
        wb_sel(9'b000000010); check("LSL: shifter", write_data, 32'h5E5E5E5E);
        wb_sel(9'b000000001); check("LSR: shifter", write_data, 32'h5E5E5E5E);
        wb_sel(9'b100000000); check("LOAD: memory data", write_data, 32'hD2D2D2D2);
        wb_sel(9'b000000000); swb_is_pop = 1; #1;
        check("POP: memory data", write_data, 32'hD2D2D2D2);
        swb_pop_empty = 1; #1;
        check("POP on an empty stack: 0", write_data, 32'h00000000);
        swb_is_pop = 0; swb_pop_empty = 0; #1;
        wb_sel(9'b110000000); check("LOAD beats MOV", write_data, 32'hD2D2D2D2);
        wb_sel(9'b000000000);

        $display("-- shifter --");
        sh_is_lsr = 0; sh_imm = 32'd1;  #1; check("LSL 1", sh_result, 32'h00000002);
        sh_is_lsr = 1; sh_imm = 32'd31; #1; check("LSR 31", sh_result, 32'h00000001);
        sh_is_lsr = 1; sh_imm = 32'd1;  #1; check("LSR 1 (logical, 0 in)", sh_result, 32'h40000000);
        sh_is_lsr = 0; sh_imm = 32'h00000024; #1; check("amount = imm[4:0] (36 -> 4)", sh_result, 32'h00000010);

        $display("-- steer_inst --");
        si_running = 0; #1; check("idle: program word", id_inst, 32'h22000001);
        si_running = 1; #1; check("running: microcode word", id_inst, 32'hC0000010);

        $display("-- steer_rf_ports: normal program instruction --");
        {p_running, p_entry, p_exit} = 3'b000; #1;
        check("rd1 = {0,op1}",  p_rd1_addr, 5'd3);
        check("rd2 = {0,rd2}",  p_rd2_addr, 5'd5);
        check("wr1 = {0,Rd}",   p_wr1_addr, 5'd7);
        check("wr1 data = wb",  p_wr1_data, 32'hAAAA0001);
        check("wr1 en = reg_write", p_wr1_en, 1'b1);
        check("wr2 off",        p_wr2_en, 1'b0);
        p_reg_write = 0; #1; check("no decoded write -> wr1 off", p_wr1_en, 1'b0);
        p_reg_write = 1;

        $display("-- steer_rf_ports: microcode instruction (scratchpad bank) --");
        {p_running, p_entry, p_exit} = 3'b100; #1;
        check("rd1 = {1,op1}",  p_rd1_addr, 5'd19);
        check("rd2 = {1,rd2}",  p_rd2_addr, 5'd21);
        check("wr1 = {1,Rd}",   p_wr1_addr, 5'd23);
        check("wr1 data = wb",  p_wr1_data, 32'hAAAA0001);
        check("wr2 off",        p_wr2_en, 1'b0);

        $display("-- steer_rf_ports: ENTRY (copy operands in) --");
        {p_running, p_entry, p_exit} = 3'b010; p_reg_write = 1; #1;
        check("rd1 = program Rs", p_rd1_addr, 5'd3);
        check("rd2 = program Rt", p_rd2_addr, 5'd5);
        check("wr1 -> scratchpad R0", p_wr1_addr, 5'd16);
        check("wr1 data = Rs value", p_wr1_data, 32'hBBBB0002);
        check("wr2 -> scratchpad R1", p_wr2_addr, 5'd17);
        check("wr2 data = alu_b",  p_wr2_data, 32'hDDDD0004);
        check("wr1 en", p_wr1_en, 1'b1);
        check("wr2 en", p_wr2_en, 1'b1);
        p_clk_en = 0; #1;
        check("clk_en=0: wr1 off", p_wr1_en, 1'b0);
        check("clk_en=0: wr2 off", p_wr2_en, 1'b0);
        p_clk_en = 1;

        $display("-- steer_rf_ports: EXIT (copy product out) --");
        {p_running, p_entry, p_exit} = 3'b101; p_reg_write = 0; #1;
        check("rd1 = scratchpad R2 (low)",  p_rd1_addr, 5'd18);
        check("rd2 = scratchpad R3 (high)", p_rd2_addr, 5'd19);
        check("wr1 -> program saved Rd", p_wr1_addr, 5'd9);
        check("wr1 data = low",  p_wr1_data, 32'hBBBB0002);
        check("wr2 -> program R12", p_wr2_addr, 5'd12);
        check("wr2 data = high", p_wr2_data, 32'hCCCC0003);
        check("wr1 en (overrides decoded HALT)", p_wr1_en, 1'b1);
        check("wr2 en", p_wr2_en, 1'b1);

        $display("-- steer_rf_ports: PUSH / POP (R13 on write port 2) --");
        {p_running, p_entry, p_exit} = 3'b000; p_reg_write = 1; p_sp_write = 1; #1;
        check("wr2 -> program R13", p_wr2_addr, 5'd13);
        check("wr2 data = sp_next", p_wr2_data, 32'hEEEE0005);
        check("wr2 en", p_wr2_en, 1'b1);
        check("wr1 still the decoded Rd (POP)", p_wr1_addr, 5'd7);
        check("wr1 data = wb", p_wr1_data, 32'hAAAA0001);
        p_clk_en = 0; #1;
        check("clk_en=0: wr2 off", p_wr2_en, 1'b0);
        p_clk_en = 1; p_sp_write = 0; #1;
        check("sp_write=0: wr2 off", p_wr2_en, 1'b0);

        $display("-- commit_gate (all 32 combos) --");
        for (i = 0; i < 32; i = i + 1) begin
            {cg_clk_en, cg_reg_we, cg_mem_we, cg_running, cg_div_zero} = i; #1;
            check("reg_write = clk_en & reg_we & ~div_zero", cg_reg_write, {cg_clk_en & cg_reg_we & ~cg_div_zero});
            check("mem_write = clk_en & mem_we & ~running", cg_mem_write, {cg_clk_en & cg_mem_we & ~cg_running});
        end

        $display("-- fetch_enable (all 16 combos) --");
        for (i = 0; i < 16; i = i + 1) begin
            {fe_rst, fe_clk_en, fe_halt, fe_stall} = i; #1;
            check("inst_mem_en = ~rst", fe_inst_mem_en, {~fe_rst});
            check("pc_en = clk_en & ~halt & ~stall", fe_pc_en, {fe_clk_en & ~fe_halt & ~fe_stall});
        end

        $display("-- error_flags --");
        for (i = 0; i < 4; i = i + 1) begin
            {ef_halt, ef_div_error} = i; #1;
            check("err_f: 10 on div_error, else 01 on HALT, else 00", err_f,
                  ef_div_error ? 2'b10 : (ef_halt ? 2'b01 : 2'b00));
        end

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
