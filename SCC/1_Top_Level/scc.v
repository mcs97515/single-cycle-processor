module scc (
    input clk,
    input clk_en,
    input rst,
    input [31:0] inst_mem_v,
    input [31:0] data_mem_in_v,
    output reg [1:0] err_f,
    output reg inst_mem_en,
    output reg [31:0] inst_mem_addr_v,
    output reg [31:0] data_mem_addr_v,
    output reg [31:0] data_mem_out_v,
    output reg data_mem_rd_en,
    output reg data_mem_wr_en,
    output reg halt_f
);

    // IF / ID / EXE / MEM / WB / register file land here CP2-CP4 (owners: Uche, Aidan, Michael)

    always @(posedge clk) begin
        if (rst) begin
            err_f           <= 2'b00;
            inst_mem_en     <= 1'b0;
            inst_mem_addr_v <= 32'h0;
            data_mem_addr_v <= 32'h0;
            data_mem_out_v  <= 32'h0;
            data_mem_rd_en  <= 1'b0;
            data_mem_wr_en  <= 1'b0;
            halt_f          <= 1'b0;
        end else begin
            err_f           <= 2'b00;
            inst_mem_en     <= 1'b0;
            inst_mem_addr_v <= 32'h0;
            data_mem_addr_v <= 32'h0;
            data_mem_out_v  <= 32'h0;
            data_mem_rd_en  <= 1'b0;
            data_mem_wr_en  <= 1'b0;
            halt_f          <= 1'b0;
        end
    end

endmodule
