// Branch steering (IF stage).
//
// What: decides whether the PC is redirected and where to.
// Why: there are three sources of a redirect, and more than one can be
// active at once.
// How: a taken B.cond (from branch_resolve) goes to PC plus decode's
// immediate. A BR goes to Rd plus decode's immediate, with Rd read on
// register read port 2. A predicted B (from branch_predict) goes to the
// predicted target. B.cond and BR are the current instruction, so they win
// over the prediction, because the word at PC+4 is not on their path. With
// none, branching is 0 and steer_pc uses PC+4.

module steer_branch (
    input      [31:0] pc,               // current PC
    input      [31:0] imm,              // B.cond and BR offset from decode
    input             cond_taken,       // B.cond taken, from branch_resolve
    input             is_br,            // current instruction BR
    input      [31:0] br_base,          // Rd value for BR, branch data
    input             predict_taken,    // B at PC+4, from branch_predict
    input      [31:0] predict_target,   // target of that B
    output reg [31:0] branch_target,    // where the PC goes when branching
    output reg        branching         // redirect the PC this cycle
);

    always @(*) begin
        if (cond_taken) begin           // if ocnditional branch hit
            branching     = 1'b1;
            branch_target = pc + imm;
        end else if (is_br) begin       // if branch to register
            branching     = 1'b1;
            branch_target = br_base + imm;
        end else if (predict_taken) begin   // predicted target branch taken
            branching     = 1'b1;
            branch_target = predict_target;
        end else begin
            branching     = 1'b0;
            branch_target = 32'd0;
        end
    end

endmodule
