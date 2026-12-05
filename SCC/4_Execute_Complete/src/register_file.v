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
// is an ordinary register here, not the PC.
// Write port 2 is only used by the multiply, to copy an operand in and to
// write R12. When both ports write the same register on one edge, port 2
// wins. So MUL R12, ... ends with the high word in R12, as in the class
// emulator. steer_rf_ports builds all the addresses.

module register_file (
    input             clk,
    input             rst,
    input      [4:0]  rd1_addr,
    input      [4:0]  rd2_addr,
    input             wr1_en,
    input      [4:0]  wr1_addr,
    input      [31:0] wr1_data,
    input             wr2_en,
    input      [4:0]  wr2_addr,
    input      [31:0] wr2_data,
    output reg [31:0] rd1_data,
    output reg [31:0] rd2_data
);

    reg [31:0] regs [0:31];
    integer i;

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

    // Writes. Port 2 comes second, so it wins a tie.
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'h0;
        end else begin
            if (wr1_en && wr1_addr[3:0] != 4'd14)
                regs[wr1_addr] <= wr1_data;
            if (wr2_en && wr2_addr[3:0] != 4'd14)
                regs[wr2_addr] <= wr2_data;
        end
    end

endmodule
