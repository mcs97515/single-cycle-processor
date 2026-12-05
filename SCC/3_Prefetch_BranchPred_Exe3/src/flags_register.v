// MAIN FILE - FLAGS (NZCV) REGISTER
//
// Latches the ALU's flags on the clock edge of any instruction with
// set_flags = 1 (ADDS/SUBS/ANDS/ORS/XORS/MULS and CMP). Cleared on reset.
// Gated by clk_en like every other piece of architectural state, so a
// paused core doesn't re-apply the same instruction's flags.
// (MOVF/SAVF, which read/write the flags as a register, are not wired yet.)

module flags_register (
    input      clk,
    input      rst,
    input      clk_en,
    input      set_flags,
    input      n_in,
    input      z_in,
    input      c_in,
    input      v_in,
    output reg n,
    output reg z,
    output reg c,
    output reg v
);

    always @(posedge clk) begin
        if (rst) begin
            n <= 1'b0;
            z <= 1'b0;
            c <= 1'b0;
            v <= 1'b0;
        end else if (clk_en && set_flags) begin
            n <= n_in;
            z <= z_in;
            c <= c_in;
            v <= v_in;
        end
    end

endmodule
