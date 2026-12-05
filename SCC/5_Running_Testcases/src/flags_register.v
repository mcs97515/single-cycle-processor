// Flags register (REGS).
//
// What: holds the N, Z, C, V flags, as a program set and a scratchpad set, and
// the S (stack full) flag.
// Why: the multiply microcode uses CMP, ANDS and ADDS, which set flags. The
// scratchpad set keeps those from changing the flags the program sees.
// How: bank (the microcode handler's running signal) picks which set the
// current instruction reads, for branch_resolve and MOVF, and which set a
// flag-setting instruction writes.
// SAVF always writes the program set, from bits 3-0 of its register
// (N, Z, C, V). That is how MULS and DIVS pass their flags out of the
// microcode. A program SAVF also loads S from bit 4. A microcode SAVF leaves
// S alone, since MULS and DIVS do not change it.
// S has one copy, the program's. PUSH sets it when the stack becomes full
// and POP clears it (s_set, s_clr from stack_unit). ALU instructions never
// change it.
// Every write needs clk_en. block is high on a multiply or divide's entry
// cycle and on a divide by zero, and stops all writes, so the instruction's
// own word never sets flags.

module flags_register (
    input             clk,           // clock
    input             rst,           // clears every flag
    input             clk_en,        // core clock enable
    input             bank,          // 0 program flags, 1 scratchpad flags
    input             block,         // no flag writes this cycle
    input             set_flags,     // flag-setting ALU instruction
    input             n_in,          // ALU N
    input             z_in,          // ALU Z
    input             c_in,          // ALU C
    input             v_in,          // ALU V
    input             savf,          // SAVF instruction
    input      [31:0] savf_data,     // SAVF's register value, bits 4-0 used
    input             s_set,         // PUSH filled the stack
    input             s_clr,         // POP removed an entry
    output reg        s,             // S, the stack-full flag
    output reg        n,             // N of the selected set
    output reg        z,             // Z of the selected set
    output reg        c,             // C of the selected set
    output reg        v              // V of the selected set
);

    reg pn, pz, pc, pv;   // program flags
    reg sn, sz, sc, sv;   // scratchpad flags
    reg ps;               // S (program only)
    reg [3:0] p_d, s_d;   // next program and scratchpad NZCV
    reg       ps_d;       // next S

    // Read the selected set.
    always @(*) begin
        if (bank)
            {n, z, c, v} = {sn, sz, sc, sv};
        else
            {n, z, c, v} = {pn, pz, pc, pv};
        s = ps;
    end

    // Next flag values, all decisions combinational (blocking =). The clocked
    // block below only stores them (nonblocking <=).
    always @(*) begin
        p_d  = {pn, pz, pc, pv};
        s_d  = {sn, sz, sc, sv};
        ps_d = ps;
        if (!block) begin
            if (savf && !bank)
                ps_d = savf_data[4];
            else if (s_set)
                ps_d = 1'b1;
            else if (s_clr)
                ps_d = 1'b0;

            if (savf)
                p_d = savf_data[3:0];
            else if (set_flags && !bank)
                p_d = {n_in, z_in, c_in, v_in};
            else if (set_flags && bank)
                s_d = {n_in, z_in, c_in, v_in};
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            {pn, pz, pc, pv} <= 4'b0000;
            {sn, sz, sc, sv} <= 4'b0000;
            ps <= 1'b0;
        end else if (clk_en) begin
            {pn, pz, pc, pv} <= p_d;
            {sn, sz, sc, sv} <= s_d;
            ps               <= ps_d;
        end
    end

endmodule
