// Picks the register-file read port 2 address.
// Normally op2_reg (bits 16-13). STOR's data source register lives in the
// dest field (bits 24-21) and its op2 bits overlap the immediate, so for a
// store, port 2 reads dest_reg instead. Keeps the register file at two read
// ports.

module steer_rf_read2 (
    input  [3:0] op2_reg,
    input  [3:0] dest_reg,
    input        is_store,
    output [3:0] read2_reg
);

    mux2 #(.WIDTH(4)) u_mux (
        .in0 (op2_reg),
        .in1 (dest_reg),
        .sel (is_store),
        .out (read2_reg)
    );

endmodule
