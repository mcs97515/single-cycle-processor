// Stack unit (MEM stage).
//
// What: works out the memory address, the new R13 and the S flag change for
// PUSH and POP, and passes the ALU result through as the address for
// everything else.
// Why: PUSH and POP use R13 (the stack pointer) as the address, and they
// also move R13, all in one cycle. The ALU is not free to do both, so this
// unit does the stack arithmetic itself.
// How: the stack is 16 words, from STACK_BASE up to STACK_TOP = STACK_BASE +
// 64. R13 = STACK_BASE means empty and R13 = STACK_TOP means full. This
// follows the class emulator (ISA F2026.3):
//   PUSH Rd  not full: store Rd at [R13], R13 = R13 + 4, set S if now full.
//            full: store Rd at STACK_TOP - 4 (the top word), R13 and S
//            unchanged.
//   POP Rd   not empty: R13 = R13 - 4, Rd = [R13], clear S.
//            empty: Rd = 0, R13 unchanged.
// sp_next goes to register write port 2. For POP R13 the popped value wins,
// as in the emulator, so the R13 update is skipped.

module stack_unit #(
    parameter [31:0] STACK_BASE = 32'h0000FFC0
) (
    input             is_push,      // PUSH
    input             is_pop,       // POP
    input      [3:0]  dest_reg,     // Rd
    input      [31:0] sp,           // R13, from read port 1
    input      [31:0] alu_result,   // address for LOAD and STOR
    output reg [31:0] mem_addr,     // data memory address
    output reg        sp_write,     // write sp_next to R13
    output reg [31:0] sp_next,      // R13 + 4 (PUSH) or R13 - 4 (POP)
    output reg        pop_empty,    // POP on an empty stack: Rd = 0
    output reg        s_set,        // PUSH filled the stack
    output reg        s_clr         // POP removed an entry
);

    localparam [31:0] STACK_TOP = STACK_BASE + 32'd64;

    reg full, empty;

    always @(*) begin
        full  = (sp >= STACK_TOP);
        empty = (sp <= STACK_BASE);

        mem_addr  = alu_result;
        sp_write  = 1'b0;
        sp_next   = sp;
        pop_empty = 1'b0;
        s_set     = 1'b0;
        s_clr     = 1'b0;

        if (is_push) begin
            if (full) begin
                mem_addr = STACK_TOP - 32'd4;
            end else begin
                mem_addr = sp;
                sp_next  = sp + 32'd4;
                sp_write = 1'b1;
                s_set    = (sp + 32'd4 >= STACK_TOP);
            end
        end else if (is_pop) begin
            if (empty) begin
                pop_empty = 1'b1;
            end else begin
                mem_addr = sp - 32'd4;
                sp_next  = sp - 32'd4;
                sp_write = (dest_reg != 4'd13);
                s_clr    = 1'b1;
            end
        end
    end

endmodule
