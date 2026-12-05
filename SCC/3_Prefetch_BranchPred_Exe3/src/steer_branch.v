// Picks the branch target that steer_pc should redirect to, and whether to
// redirect at all, from the two branch sources:
//   - cond_taken: the CURRENT instruction is a B.cond that branch_resolve.v
//     resolved as taken against the flags; target = pc + imm (decode's
//     sign-extended imm16)
//   - predict_taken / predict_target: an unconditional B predicted in IF by
//     branch_predict.v -- either the prefetched word at PC+4 (zero-cycle
//     skip) or the current word (fallback)
// A taken B.cond has priority: when it fires, the word at PC+4 isn't on
// the taken path, so a B sitting there must not redirect the PC.
// If neither fires, branching = 0 and branch_target = 0 (steer_pc takes PC+4).

module steer_branch(
    input  [31:0] pc,
    input  [31:0] imm,
    input         cond_taken,
    input         predict_taken,
    input  [31:0] predict_target,
    output reg [31:0] branch_target,
    output reg        branching
);

always @(*) begin
    if (cond_taken) begin
        branching     = 1'b1;
        branch_target = pc + imm;
    end else if (predict_taken) begin
        branching     = 1'b1;
        branch_target = predict_target;
    end else begin
        branching     = 1'b0;
        branch_target = 32'd0;
    end
end

endmodule
