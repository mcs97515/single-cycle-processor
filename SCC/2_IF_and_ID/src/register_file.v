// MAIN FILE - REGISTER FILE MODULE
//
// 16 general-purpose registers per the SCC ISA (register fields are 4 bits
// wide -- single_cycle_computer_reference.md, "Architecture Details"):
//   R14 = XZR, hardwired to 0. Writes to it are silently dropped (the ISA
//         doc requires hardware to block writes to R14; it must also read
//         as zero even before any write is attempted, handled below).
//   R15 = architecturally the PC, but program_counter.v already owns real
//         fetch addressing for this design. R15's slot here is just an
//         ordinary read/write register for now -- it is NOT aliased to the
//         real PC. Wiring R15 to program_counter.v (if ever needed) is
//         EXE-stage/CP3+ work, not CP2.
//   R12/R13 (temp / stack pointer, F2026.2 PUSH/POP) get no hardware write
//   protection here -- they're ordinary registers with a software-only
//   convention role; nothing in this file treats them specially.
//
// Two combinational read ports (op1/op2, matching decode.v's op1_reg /
// op2_reg outputs) and one synchronous write port (matching decode.v's
// dest_reg output plus a reg_write_en control the ID stage supplies).
// No ALU/EXE hookup yet -- CP2 only requires the register file to exist
// and behave correctly in isolation ("Register files are complete"); write_data
// is driven by whatever wires it up (currently a placeholder in scc.v,
// since there's no ALU result to write yet).

module register_file (
    input         clk,
    input         rst,
    input         reg_write_en,
    input  [3:0]  dest_reg,
    input  [3:0]  op1_reg,
    input  [3:0]  op2_reg,
    input  [31:0] write_data,
    output [31:0] op1_data,
    output [31:0] op2_data
);

    reg [31:0] regs [0:15];
    integer i;

    // Combinational reads. R14 (XZR) always reads 0 regardless of what's
    // stored in regs[14] -- belt-and-suspenders on top of the write-block
    // below, so XZR reads correctly even before the first reset.
    assign op1_data = (op1_reg == 4'd14) ? 32'h0 : regs[op1_reg];
    assign op2_data = (op2_reg == 4'd14) ? 32'h0 : regs[op2_reg];

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 16; i = i + 1)
                regs[i] <= 32'h0;
        end else if (reg_write_en && dest_reg != 4'd14) begin
            regs[dest_reg] <= write_data;
        end
    end

endmodule
