module program_counter (
    input clk,
    input rst,
    input clk_en,
    input [31:0] pc_in,
    output reg [31:0] pc_out
);

// 32-bit program counter module (pc_out = pc_in on rising edge of clk, reset to 0 on rst)
// 4-bit adding happens outside of module, so pc_in is already the next instruction address when passed in.
always @(posedge clk) begin
    if (rst) begin
        pc_out <= 0;
    end else if (clk_en) begin

        pc_out <= pc_in;
    end
end

endmodule
