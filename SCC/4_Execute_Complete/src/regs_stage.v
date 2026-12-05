// Registers. Structural only: instances and wires.
//
// What: the register file and the NZCV flags, with the logic that drives
// their ports.
// Why: both have a program copy and a scratchpad copy for the microcode, so a
// multiply cannot change any register or flag the program can see.
// How: steer_rf_ports builds the 5-bit {bank, reg} addresses. Normal
// instructions use bank 0 and micro-ops use bank 1. On a multiply's first
// cycle it copies the operands into the scratchpad bank, and on its last cycle it
// copies the product out to Rd and R12. flags_register keeps program and
// scratchpad NZCV and picks a set with the same bank signal.

module regs_stage (
    input         clk,
    input         rst,
    input         clk_en,
    // microcode handler
    input         running,
    input         entry,
    input         exit,
    input  [3:0]  saved_rd,
    // register numbers from ID
    input  [3:0]  op1_reg,
    input  [3:0]  read2_reg,
    input  [3:0]  dest_reg,
    // write back
    input         reg_write,         // from the commit gate
    input  [31:0] wb_data,
    input  [31:0] alu_b,             // the multiplier operand on a multiply's first cycle
    // flags
    input         set_flags,
    input         n_in,
    input         z_in,
    input         c_in,
    input         v_in,
    input         savf,
    // outputs
    output [31:0] op1_data,          // read port 1
    output [31:0] op2_data,          // read port 2 (also the STOR data)
    output        flag_n,
    output        flag_z,
    output        flag_c,
    output        flag_v
);

    wire [4:0]  rd1_addr, rd2_addr, wr1_addr, wr2_addr;
    wire        wr1_en, wr2_en;
    wire [31:0] wr1_data, wr2_data;

    steer_rf_ports u_steer_rf_ports (
        .clk_en    (clk_en),
        .running   (running),
        .entry     (entry),
        .exit      (exit),
        .op1_reg   (op1_reg),
        .read2_reg (read2_reg),
        .dest_reg  (dest_reg),
        .saved_rd  (saved_rd),
        .reg_write (reg_write),
        .wb_data   (wb_data),
        .rd1_data  (op1_data),
        .rd2_data  (op2_data),
        .alu_b     (alu_b),
        .rd1_addr  (rd1_addr),
        .rd2_addr  (rd2_addr),
        .wr1_en    (wr1_en),
        .wr1_addr  (wr1_addr),
        .wr1_data  (wr1_data),
        .wr2_en    (wr2_en),
        .wr2_addr  (wr2_addr),
        .wr2_data  (wr2_data)
    );

    register_file u_register_file (
        .clk      (clk),
        .rst      (rst),
        .rd1_addr (rd1_addr),
        .rd2_addr (rd2_addr),
        .wr1_en   (wr1_en),
        .wr1_addr (wr1_addr),
        .wr1_data (wr1_data),
        .wr2_en   (wr2_en),
        .wr2_addr (wr2_addr),
        .wr2_data (wr2_data),
        .rd1_data (op1_data),
        .rd2_data (op2_data)
    );

    flags_register u_flags_register (
        .clk       (clk),
        .rst       (rst),
        .clk_en    (clk_en),
        .bank      (running),
        .block     (entry),
        .set_flags (set_flags),
        .n_in      (n_in),
        .z_in      (z_in),
        .c_in      (c_in),
        .v_in      (v_in),
        .savf      (savf),
        .savf_data (op2_data),         // SAVF's register comes through read port 2
        .n         (flag_n),
        .z         (flag_z),
        .c         (flag_c),
        .v         (flag_v)
    );

endmodule
