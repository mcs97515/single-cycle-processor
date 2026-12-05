// Read port 2 register select (ID stage).
//
// What: picks which register read port 2 reads.
// Why: STOR, MOVT, SAVF and BR use their Rd field as a source (the data to
// store, the low half to keep, the flags to load, the branch base). Reading
// it on port 2 keeps the register file at two read ports.
// How: a mux picks Rd (bits 24-21) when decode's reads_dest is 1, otherwise
// the op2 register (bits 16-13).

module steer_rf_read2 (
    input  [3:0] op2_reg,   // Rt
    input  [3:0] dest_reg,  // Rd
    input        use_dest,  // decode's reads_dest
    output [3:0] read2_reg  // register for read port 2
);

    mux2 #(.WIDTH(4)) u_mux (
        .in0 (op2_reg),
        .in1 (dest_reg),
        .sel (use_dest),
        .out (read2_reg)
    );

endmodule
