// Register file (REGS).
//
// What: 32 registers of 32 bits, as two banks of 16. Addresses are 5 bits,
// {bank, register}.
//   Bank 0 (0-15): the program's R0-R15.
//   Bank 1 (16-31): scratchpad R0-R15, used only by the multiply microcode.
// Why: the scratchpad bank lets a multiply run its routine without changing any
// program register. Only Rd and R12 get the result.
// How: two reads with no clock and two writes on the rising edge.
// R14 is XZR in both banks. It reads as 0 and writes to it are dropped. R15
// is an ordinary register here, not the PC. Reset clears every register
// except program R13, the stack pointer, which starts at STACK_BASE (the
// empty stack).
// Write port 2 is used by the microcode handler, to copy an operand in and
// to write R12, and by PUSH and POP to update R13. When both ports write the
// same register on one edge, port 2 wins. So MUL R12, ... ends with the high
// word in R12, as in the class emulator. steer_rf_ports builds all the
// addresses.

module register_file #(
    parameter [31:0] STACK_BASE = 32'h0000FFC0
) (
    input             clk,       // clock
    input             rst,       // clears all; program R13 = STACK_BASE
    input      [4:0]  rd1_addr,  // {bank, register}
    input      [4:0]  rd2_addr,  // {bank, register}
    input             wr1_en,    // port 1 write enable
    input      [4:0]  wr1_addr,  // {bank, register}
    input      [31:0] wr1_data,  // port 1 write data
    input             wr2_en,    // port 2 write enable (wins a tie)
    input      [4:0]  wr2_addr,  // {bank, register}
    input      [31:0] wr2_data,  // port 2 write data
    output reg [31:0] rd1_data,  // read port 1
    output reg [31:0] rd2_data   // read port 2
);

    reg [31:0] regs [0:31];
    integer i;
    reg     we1, we2;     // write enables after the R14 (XZR) check

    // Reads. R14 reads 0 in either bank.
    always @(*) begin
        if (rd1_addr[3:0] == 4'd14)
            rd1_data = 32'h0;
        else
            rd1_data = regs[rd1_addr];

        if (rd2_addr[3:0] == 4'd14)
            rd2_data = 32'h0;
        else
            rd2_data = regs[rd2_addr];
    end

    // Write enables, combinational (blocking =): writes to R14 are dropped.
    always @(*) begin
        we1 = wr1_en && (wr1_addr[3:0] != 4'd14);
        we2 = wr2_en && (wr2_addr[3:0] != 4'd14);
    end

    // Writes, stored on the clock edge (nonblocking <=). Port 2 comes second,
    // so it wins a tie.
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= (i == 13) ? STACK_BASE : 32'h0;
        end else begin
            if (we1) regs[wr1_addr] <= wr1_data;
            if (we2) regs[wr2_addr] <= wr2_data;
        end
    end

endmodule
