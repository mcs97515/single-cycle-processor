`timescale 1ns/1ns
//
// CP2 demo testbench -- per the class handout ("On GTKWave, Fetch and decode
// a selection of opcodes from the instruction memory that are loaded into
// the memory model from your testbench... The selection of opcodes should
// include a selection of instructions across the ISA including: Load,
// Store, ALU register to register and ALU immediate, Unconditional branch
// and conditional branch.").
//
// cp2_demo.mem holds exactly that selection, one instruction per address,
// plus a trailing HALT:
//   0x00  LOAD   dest=5,  ptr=9,  offset=0x30
//   0x04  STOR   src=6,   ptr=10, offset=0x40
//   0x08  ADD    (register form) dest=7, op1=1, op2=2
//   0x0C  ADD    (immediate form) dest=8, op1=3, imm=0x64
//   0x10  B      (unconditional), imm=0x8   -> branch_target = 0x18
//                (CP3: skipped by look-ahead prediction while 0x0C executes)
//   0x14  TRAP   ADD-imm dest=0xF, op1=0, imm=0xBAD -- poison word, only
//                reachable if the branch above failed to redirect the PC
//   0x18  B.cond (EQ),             imm=0x4  -> branch_target = 0x1C
//   0x1C  HALT
//
// The unconditional branch now actually redirects the PC to a non-PC+4
// target: steer_branch computes branch_target = pc + imm = 0x10 + 0x8 =
// 0x18, and steer_pc/mux2 select that over the default pc+4 (0x14) whenever
// branching=1. The 0x14 slot in memory is a deliberately obvious "poison"
// word (dest_reg=0xF, imm=0xBAD) that decode.v will happily decode as a
// harmless ADD-immediate if it's ever fetched -- but it should never be
// fetched. If steer_branch/steer_pc/the branch mux ever regress to just
// doing PC+4 here, the very next check block (expecting PC=0x18 and
// B.cond's encoding) will fail loudly, and inst_mem_v/instr_ascii will show
// the poison word instead, making the failure obvious in both the console
// log and the GTKWave trace.
//
// B.cond keeps the old imm=0x4 "lands on pc+4 anyway" trick on purpose, so
// there's still a same-target-as-fallthrough branch in the mix for
// contrast against the real redirect above -- consistent with the
// handout's "no execution has to happen, this is only decode" for CP2.
//
// Reset is held for exactly 3 clocks per the handout, then fetching starts,
// one instruction per clock. Every check below taps decode's outputs via a
// hierarchical path into the instantiated scc_f26_top -- decode's control
// signals aren't (and shouldn't be) on scc_f26_top's finalized top-level
// port list, so this is the standard way to probe them from a testbench.

module cp2_demo_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire halt_f;
    wire [1:0] err_f;
    wire [31:0] inst_mem_v;
    wire [31:0] data_mem_in_v;

    scc_f26_top #(.MEM_FILE("cp2_demo.mem")) dut (
        .clk           (clk),
        .clk_en        (clk_en),
        .rst           (rst),
        .halt_f        (halt_f),
        .err_f         (err_f),
        .inst_mem_v    (inst_mem_v),
        .data_mem_in_v (data_mem_in_v)
    );

    always #5 clk = ~clk;

    // -- ASCII mnemonic signal for GTKWave --
    // A live, combinational trace of whatever instruction is currently at
    // the ID stage -- built from decode's own classification/control
    // outputs (not hardcoded per PC address), so it stays correct for any
    // program, not just this demo's 7 instructions. In GTKWave: add
    // instr_ascii from the SST pane, then right-click the trace -> Data
    // Format -> ASCII, to see it as text instead of hex while scrubbing.
    reg [8*4-1:0]  alu_name;
    reg [8*32-1:0] instr_ascii;

    always @(*) begin
        case (dut.u_scc.u_id.u_decode.alu_op)
            3'b000:  alu_name = "MUL";
            3'b001:  alu_name = "ADD";
            3'b010:  alu_name = "SUB";
            3'b011:  alu_name = "AND";
            3'b100:  alu_name = "OR";
            3'b101:  alu_name = "XOR";
            3'b110:  alu_name = "NOT";
            default: alu_name = "ALU?";
        endcase

        if (dut.u_scc.u_id.u_decode.is_load)
            $sformat(instr_ascii, "LOAD R%0d,[R%0d+0x%0h]",
                dut.u_scc.u_id.u_decode.dest_reg, dut.u_scc.u_id.u_decode.op1_reg, dut.u_scc.u_id.u_decode.imm);
        else if (dut.u_scc.u_id.u_decode.is_store)
            $sformat(instr_ascii, "STOR R%0d,[R%0d+0x%0h]",
                dut.u_scc.u_id.u_decode.dest_reg, dut.u_scc.u_id.u_decode.op1_reg, dut.u_scc.u_id.u_decode.imm);
        else if (dut.u_scc.u_id.u_decode.is_alu_reg)
            $sformat(instr_ascii, "%0s R%0d,R%0d,R%0d",
                alu_name, dut.u_scc.u_id.u_decode.dest_reg, dut.u_scc.u_id.u_decode.op1_reg, dut.u_scc.u_id.u_decode.op2_reg);
        else if (dut.u_scc.u_id.u_decode.is_alu_imm)
            $sformat(instr_ascii, "%0s R%0d,R%0d,#0x%0h",
                alu_name, dut.u_scc.u_id.u_decode.dest_reg, dut.u_scc.u_id.u_decode.op1_reg, dut.u_scc.u_id.u_decode.imm);
        else if (dut.u_scc.u_id.u_decode.is_branch_uncond)
            $sformat(instr_ascii, "B #0x%0h", dut.u_scc.u_id.u_decode.imm);
        else if (dut.u_scc.u_id.u_decode.is_branch_cond)
            $sformat(instr_ascii, "B.cond(%0d) #0x%0h",
                dut.u_scc.u_id.u_decode.condition, dut.u_scc.u_id.u_decode.imm);
        else if (dut.u_scc.u_id.u_decode.is_halt)
            instr_ascii = "HALT";
        else if (dut.u_scc.u_id.u_decode.instruction[31:25] == 7'b1100100)
            instr_ascii = "NOP";
        else
            instr_ascii = "???";
    end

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

    task check_bit;
        input [255:0] name;
        input actual;
        input expected;
        begin
            if (actual !== expected)
                $display("FAIL: %0s expected %b got %b", name, expected, actual);
            else
                $display("PASS: %0s = %b", name, actual);
        end
    endtask

    // ASCII banner for the instruction currently at the fetch stage -- makes
    // stepping through the console log (or lining it up against GTKWave)
    // easier to follow than the raw hex alone.
    task show_instr;
        input [8*48-1:0] mnemonic;
        input [31:0] pc;
        input [31:0] word;
        reg [8*50-1:0] line;
        begin
            $sformat(line, "PC=0x%0h  INSTR=0x%08h  %0s", pc, word, mnemonic);
            $display(" ");
            $display("+----------------------------------------------------+");
            $display("|  %-50s|", line);
            $display("+----------------------------------------------------+");
        end
    endtask

    initial begin
        $dumpfile("cp2_demo_dump.vcd");
        $dumpvars(0, cp2_demo_tb);

        // -- reset held for exactly 3 clocks --
        repeat (3) @(posedge clk);
        #1;   // release reset just AFTER the edge, never on it (race: PC vs register file)
        check("PC still 0 during reset", dut.u_scc.inst_mem_addr_v, 32'h0);
        rst = 1'b0;
        #1;

        // -- 0x00: LOAD --
        // Valid immediately once reset deasserts -- PC only updates ON a
        // clock edge, so the value it already holds (0, from reset) is
        // what's fetched+decoded right now, before any further edge.
        show_instr("LOAD  R5, [R9 + 0x30]", dut.u_scc.inst_mem_addr_v, inst_mem_v);
        check("PC", dut.u_scc.inst_mem_addr_v, 32'h00000000);
        check("inst_mem_v", inst_mem_v, 32'h80B20030);
        check_bit("is_load",      dut.u_scc.u_id.u_decode.is_load,      1'b1);
        check_bit("is_store",     dut.u_scc.u_id.u_decode.is_store,     1'b0);
        check_bit("is_alu_reg",   dut.u_scc.u_id.u_decode.is_alu_reg,   1'b0);
        check_bit("is_alu_imm",   dut.u_scc.u_id.u_decode.is_alu_imm,   1'b0);
        check_bit("is_branch",    dut.u_scc.u_id.u_decode.is_branch,    1'b0);
        check_bit("reg_write_en", dut.u_scc.u_id.u_decode.reg_write_en, 1'b1);
        check_bit("mem_read_en",  dut.u_scc.u_id.u_decode.mem_read_en,  1'b1);
        check_bit("mem_write_en", dut.u_scc.u_id.u_decode.mem_write_en, 1'b0);
        check("dest_reg", dut.u_scc.u_id.u_decode.dest_reg, 4'h5);
        check("op1_reg (pointer)", dut.u_scc.u_id.u_decode.op1_reg, 4'h9);
        check("imm (offset)", dut.u_scc.u_id.u_decode.imm, 32'h00000030);

        // -- 0x04: STOR --
        @(posedge clk); #1;
        show_instr("STOR  R6, [R10 + 0x40]", dut.u_scc.inst_mem_addr_v, inst_mem_v);
        check("PC", dut.u_scc.inst_mem_addr_v, 32'h00000004);
        check("inst_mem_v", inst_mem_v, 32'h82D40040);
        check_bit("is_load",      dut.u_scc.u_id.u_decode.is_load,      1'b0);
        check_bit("is_store",     dut.u_scc.u_id.u_decode.is_store,     1'b1);
        check_bit("reg_write_en", dut.u_scc.u_id.u_decode.reg_write_en, 1'b0);
        check_bit("mem_read_en",  dut.u_scc.u_id.u_decode.mem_read_en,  1'b0);
        check_bit("mem_write_en", dut.u_scc.u_id.u_decode.mem_write_en, 1'b1);
        check("dest_reg (src value reg)", dut.u_scc.u_id.u_decode.dest_reg, 4'h6);
        check("op1_reg (pointer)", dut.u_scc.u_id.u_decode.op1_reg, 4'hA);
        check("imm (offset)", dut.u_scc.u_id.u_decode.imm, 32'h00000040);

        // -- 0x08: ADD (register form) --
        @(posedge clk); #1;
        show_instr("ADD   R7, R1, R2", dut.u_scc.inst_mem_addr_v, inst_mem_v);
        check("PC", dut.u_scc.inst_mem_addr_v, 32'h00000008);
        check("inst_mem_v", inst_mem_v, 32'h62E24000);
        check_bit("is_alu_reg",   dut.u_scc.u_id.u_decode.is_alu_reg,   1'b1);
        check_bit("is_alu_imm",   dut.u_scc.u_id.u_decode.is_alu_imm,   1'b0);
        check_bit("reg_write_en", dut.u_scc.u_id.u_decode.reg_write_en, 1'b1);
        check_bit("alu_src_imm",  dut.u_scc.u_id.u_decode.alu_src_imm,  1'b0);
        check("alu_op (Add=001)", dut.u_scc.u_id.u_decode.alu_op, 3'b001);
        check("dest_reg", dut.u_scc.u_id.u_decode.dest_reg, 4'h7);
        check("op1_reg", dut.u_scc.u_id.u_decode.op1_reg, 4'h1);
        check("op2_reg", dut.u_scc.u_id.u_decode.op2_reg, 4'h2);

        // -- 0x0C: ADD (immediate form) --
        @(posedge clk); #1;
        show_instr("ADD   R8, R3, #0x64", dut.u_scc.inst_mem_addr_v, inst_mem_v);
        check("PC", dut.u_scc.inst_mem_addr_v, 32'h0000000C);
        check("inst_mem_v", inst_mem_v, 32'h23060064);
        check_bit("is_alu_imm",   dut.u_scc.u_id.u_decode.is_alu_imm,   1'b1);
        check_bit("is_alu_reg",   dut.u_scc.u_id.u_decode.is_alu_reg,   1'b0);
        check_bit("reg_write_en", dut.u_scc.u_id.u_decode.reg_write_en, 1'b1);
        check_bit("alu_src_imm",  dut.u_scc.u_id.u_decode.alu_src_imm,  1'b1);
        check("alu_op (Add=001)", dut.u_scc.u_id.u_decode.alu_op, 3'b001);
        check("dest_reg", dut.u_scc.u_id.u_decode.dest_reg, 4'h8);
        check("op1_reg", dut.u_scc.u_id.u_decode.op1_reg, 4'h3);
        check("imm", dut.u_scc.u_id.u_decode.imm, 32'h00000064);

        // CP3 look-ahead prediction: while the ADD at 0x0C executes, the
        // second instruction port prefetches 0x10 and sees the unconditional
        // B (imm=8). branch_predict redirects straight to its target,
        // 0x10 + 0x8 = 0x18, so the B at 0x10 is never fetched as the current
        // instruction (zero cycles), and the poison word at 0x14 is skipped too.
        check("prefetch addr (PC+4)", dut.u_scc.inst_mem2_addr_v, 32'h00000010);
        check("prefetched word = B #0x8", dut.inst_mem2_v, 32'hC0000008);
        check_bit("predict_taken (look-ahead)", dut.u_scc.u_if.predict_taken, 1'b1);
        check_bit("branching (steer_branch)", dut.u_scc.u_if.branching, 1'b1);
        check("branch_target", dut.u_scc.u_if.branch_target, 32'h00000018);

        // -- 0x18: B.cond (EQ) -- the PC should have jumped here directly
        // from 0x0C, skipping both the B at 0x10 and the poison word at 0x14.
        // Reaching this point with the correct encoding below is the actual
        // assertion that the look-ahead really redirected the PC.
        @(posedge clk); #1;
        show_instr("B.EQ  #0x4  (-> 0x1C)", dut.u_scc.inst_mem_addr_v, inst_mem_v);
        check("PC", dut.u_scc.inst_mem_addr_v, 32'h00000018);
        check("inst_mem_v", inst_mem_v, 32'hC2000004);
        check_bit("is_branch_cond",   dut.u_scc.u_id.u_decode.is_branch_cond,   1'b1);
        check_bit("is_branch_uncond", dut.u_scc.u_id.u_decode.is_branch_uncond, 1'b0);
        check_bit("is_branch",        dut.u_scc.u_id.u_decode.is_branch,        1'b1);
        check("condition (EQ=0000)", dut.u_scc.u_id.u_decode.condition, 4'h0);
        // CP3: B.cond is now resolved against real flags. Nothing in this
        // program sets flags, so Z=0 from reset and B.EQ is NOT taken --
        // it falls through to PC+4, which is 0x1C either way (imm=4).
        check_bit("cond_taken (Z=0 -> EQ false)", dut.u_scc.cond_taken, 1'b0);
        check_bit("branching", dut.u_scc.u_if.branching, 1'b0);

        // -- 0x1C: HALT --
        @(posedge clk); #1;
        show_instr("HALT", dut.u_scc.inst_mem_addr_v, inst_mem_v);
        check("PC", dut.u_scc.inst_mem_addr_v, 32'h0000001C);
        check("inst_mem_v", inst_mem_v, 32'hD0000000);
        check_bit("is_halt", dut.u_scc.u_id.u_decode.is_halt, 1'b1);
        check_bit("halt_f",  halt_f,                     1'b1);
        check_bit("is_branch", dut.u_scc.u_id.u_decode.is_branch, 1'b0);

        // a couple extra cycles so the waveform settles past the last fetch
        repeat (2) @(posedge clk);

        $finish;
    end
endmodule
