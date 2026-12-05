// Program counter (IF stage).
//
// What: holds the address of the current instruction.
// Why: it is the state that moves the program forward one instruction per
// clock.
// How: on each rising edge it loads pc_in (the next PC from steer_pc) when
// clk_en is high. fetch_enable drops clk_en on HALT and while a multiply's
// microcode runs, so the PC holds. Reset sets it to 0.

module program_counter (
    input             clk,
    input             rst,
    input             clk_en,
    input      [31:0] pc_in,
    output reg [31:0] pc_out
);

    always @(posedge clk) begin
        if (rst)
            pc_out <= 32'h0;
        else if (clk_en)
            pc_out <= pc_in;
    end

endmodule
