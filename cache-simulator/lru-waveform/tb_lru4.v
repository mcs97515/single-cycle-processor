// Testbench: one 4-way set walks through the access sequence
//   A, B, C, D (misses that fill the set), A (hit), E (miss), C (hit)
// and records a waveform in lru4.vcd.
// Run:  iverilog -g2005 -o tb_lru4 tb_lru4.v lru_matrix.v && vvp tb_lru4
`timescale 1ns/1ps
module tb_lru4;
  reg        clk = 0, rst = 1, access = 0;
  reg  [3:0] used = 4'b0000;
  wire [3:0] victim;
  reg  [8*8-1:0] step;        // text label shown in the waveform viewer
  integer errors = 0;

  // Named copies of the six pair bits (1 = first way used more recently) for the waveform
  wire M01 = dut.M[0], M02 = dut.M[1], M03 = dut.M[2];
  wire M12 = dut.M[3], M13 = dut.M[4], M23 = dut.M[5];
  // Victim as a way number instead of one-hot
  wire [1:0] victim_way = victim[3] ? 2'd3 : victim[2] ? 2'd2 : victim[1] ? 2'd1 : 2'd0;

  lru_matrix #(.N(4)) dut (.clk(clk), .rst(rst), .access(access), .used(used), .victim(victim));

  always #5 clk = ~clk;       // 10 ns clock

  // One access: on a miss the victim way is filled; on a hit the given way is used.
  // `expect_after` is the victim we expect once the access has been clocked in.
  task do_access(input [8*8-1:0] label, input is_hit, input [3:0] hit_way, input [3:0] expect_after);
    begin
      step   = label;
      used   = is_hit ? hit_way : victim;
      access = 1;
      @(posedge clk); #1;
      access = 0; used = 4'b0000;
      if (victim !== expect_after) begin
        errors = errors + 1;
        $display("MISMATCH after %0s: victim=%b expected %b", label, victim, expect_after);
      end else
        $display("%-8s M=%b  victim=%b", label, dut.M, victim);
      @(negedge clk);
    end
  endtask

  initial begin
    $dumpfile("lru4.vcd");
    $dumpvars(0, tb_lru4);
    step = "reset";
    @(negedge clk); @(negedge clk); rst = 0;    // reset order: way 0 newest ... way 3 oldest
    $display("reset    M=%b  victim=%b", dut.M, victim);

    //        label        hit?  hit way   victim expected afterwards
    do_access("A miss",    0,    4'b0000,  4'b0100);  // A fills way 3
    do_access("B miss",    0,    4'b0000,  4'b0010);  // B fills way 2
    do_access("C miss",    0,    4'b0000,  4'b0001);  // C fills way 1
    do_access("D miss",    0,    4'b0000,  4'b1000);  // D fills way 0; A (way 3) is now LRU
    do_access("A hit",     1,    4'b1000,  4'b0100);  // A used again; B (way 2) is now LRU
    do_access("E miss",    0,    4'b0000,  4'b0010);  // E evicts B in way 2; C (way 1) is now LRU
    do_access("C hit",     1,    4'b0010,  4'b0001);  // C used again; D (way 0) is now LRU
    step = "done";
    @(negedge clk);
    $display("%0d errors", errors);
    $finish;
  end
endmodule
