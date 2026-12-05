// Register file port steering.
//
// What: builds the register file's two read addresses, two write addresses,
// write data and write enables.
// Why: the register file has a program bank and a scratchpad bank for the
// multiply microcode, and a multiply has to copy its operands in and its
// product out. Those moves need ports the normal instruction does not use.
// How: addresses are 5 bits, {bank, register}. Bank 0 is the program's
// R0-R15 and bank 1 is the microcode's scratchpad R0-R15.
//   Normal instruction: bank 0, write port 1 takes the write back value.
//   Microcode step: the same, in bank 1.
//   Multiply entry: scratchpad R0 gets the Rs value from read port 1, and scratchpad
//   R1 gets the multiplier (Rt or the immediate) on write port 2.
//   Multiply exit: read scratchpad R2 and R3 (the product), write R2 to the
//   program's Rd on port 1 and R3 to the program's R12 on port 2.
//   PUSH and POP: port 2 writes the new stack pointer to the program's R13
//   (sp_write, sp_next from stack_unit). POP's Rd uses port 1 as normal.
// On entry and exit the decoded instruction's own write is not used.

module steer_rf_ports (
    input             clk_en,       // core clock enable
    input             running,      // microcode is running
    input             entry,        // multiply starts this cycle
    input             exit,         // multiply finishes this cycle
    input      [3:0]  op1_reg,      // read port 1 register (Rs)
    input      [3:0]  read2_reg,    // read port 2 register (Rt or Rd)
    input      [3:0]  dest_reg,     // Rd
    input      [3:0]  saved_rd,     // the multiply's Rd, kept by the handler
    input             reg_write,    // normal register write, already gated by clk_en
    input      [31:0] wb_data,      // write back value
    input      [31:0] rd1_data,     // register file read port 1
    input      [31:0] rd2_data,     // register file read port 2
    input      [31:0] alu_b,        // multiplier operand on the entry cycle
    input             sp_write,     // PUSH or POP moves R13
    input      [31:0] sp_next,      // the new R13
    output reg [4:0]  rd1_addr,     // read port 1 {bank, register}
    output reg [4:0]  rd2_addr,     // read port 2 {bank, register}
    output reg        wr1_en,       // port 1 write enable
    output reg [4:0]  wr1_addr,     // port 1 {bank, register}
    output reg [31:0] wr1_data,     // port 1 write data
    output reg        wr2_en,       // port 2 write enable
    output reg [4:0]  wr2_addr,     // port 2 {bank, register}
    output reg [31:0] wr2_data      // port 2 write data
);

    reg handoff;    // entry or exit: the handler uses both write ports

    always @(*) begin
        handoff = entry | exit;

        // Reads. On exit, read the product from scratchpad R2 (address 18) and
        // scratchpad R3 (address 19).
        if (exit) begin
            rd1_addr = 5'd18;
            rd2_addr = 5'd19;
        end else begin
            rd1_addr = {running, op1_reg};
            rd2_addr = {running, read2_reg};
        end

        // Write port 1: scratchpad R0 (16) on entry, the program's Rd on exit,
        // otherwise the instruction's own Rd in the current bank.
        if (entry)
            wr1_addr = 5'd16;
        else if (exit)
            wr1_addr = {1'b0, saved_rd};
        else
            wr1_addr = {running, dest_reg};

        if (handoff) begin
            wr1_en   = clk_en;
            wr1_data = rd1_data;
        end else begin
            wr1_en   = reg_write;
            wr1_data = wb_data;
        end

        // Write port 2: scratchpad R1 (17) on entry, the program's R12 on exit,
        // the program's R13 for PUSH and POP. A PUSH or POP is never decoded
        // on an entry or exit cycle.
        wr2_en = (handoff | sp_write) & clk_en;
        if (entry) begin
            wr2_addr = 5'd17;
            wr2_data = alu_b;
        end else if (exit) begin
            wr2_addr = 5'd12;
            wr2_data = rd2_data;
        end else begin
            wr2_addr = 5'd13;
            wr2_data = sp_next;
        end
    end

endmodule
