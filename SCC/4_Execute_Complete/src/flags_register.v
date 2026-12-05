// Flags register (REGS).
//
// What: holds the N, Z, C, V flags, as a program set and a scratchpad set.
// Why: the multiply microcode uses CMP, ANDS and ADDS, which set flags. The
// scratchpad set keeps those from changing the flags the program sees.
// How: bank (the microcode handler's running signal) picks which set the
// current instruction reads, for branch_resolve and MOVF, and which set a
// flag-setting instruction writes.
// SAVF always writes the program set, from bits 3-0 of its register
// (N, Z, C, V). That is how MULS passes its flags out of the microcode. The S
// stack flag is not implemented, so bit 4 is not used.
// Every write needs clk_en. block is high on a multiply's entry cycle and
// stops all writes, so the MUL or MULS word itself never sets flags.

module flags_register (
    input             clk,
    input             rst,
    input             clk_en,
    input             bank,          // 0 program flags, 1 scratchpad flags
    input             block,         // no flag writes this cycle
    input             set_flags,     // flag-setting ALU instruction
    input             n_in,
    input             z_in,
    input             c_in,
    input             v_in,
    input             savf,          // SAVF instruction
    input      [31:0] savf_data,     // SAVF's register value, bits 3-0 used
    output reg        n,
    output reg        z,
    output reg        c,
    output reg        v
);

    reg pn, pz, pc, pv;   // program flags
    reg sn, sz, sc, sv;   // scratchpad flags

    // Read the selected set.
    always @(*) begin
        if (bank)
            {n, z, c, v} = {sn, sz, sc, sv};
        else
            {n, z, c, v} = {pn, pz, pc, pv};
    end

    always @(posedge clk) begin
        if (rst) begin
            {pn, pz, pc, pv} <= 4'b0000;
            {sn, sz, sc, sv} <= 4'b0000;
        end else if (clk_en && !block) begin
            if (savf)
                {pn, pz, pc, pv} <= savf_data[3:0];
            else if (set_flags && !bank)
                {pn, pz, pc, pv} <= {n_in, z_in, c_in, v_in};
            else if (set_flags && bank)
                {sn, sz, sc, sv} <= {n_in, z_in, c_in, v_in};
        end
    end

endmodule
