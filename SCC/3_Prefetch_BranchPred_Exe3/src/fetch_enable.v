// IF-stage enables.
//   inst_mem_en: instruction fetch is enabled whenever the core is out of
//                reset.
//   pc_en:       the PC advances only when clk_en is high and the current
//                instruction is not HALT -- on HALT the PC stops, so the core
//                stays parked on the HALT instruction.
// Lives in its own module (not inline in scc.v) so scc.v stays purely
// structural -- CP2 feedback: no logic or flip-flops at the scc.v level.

module fetch_enable (
    input  rst,
    input  clk_en,
    input  halt_f,
    output inst_mem_en,
    output pc_en
);

    assign inst_mem_en = ~rst;
    assign pc_en       = clk_en & ~halt_f;

endmodule
