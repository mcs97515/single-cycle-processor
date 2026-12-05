// Microcode ROM (SCC level).
//
// What: holds the multiply microcode, 256 instructions in 1 KB.
// Why: the CP4 handout asks for the microcode ROM as its own Verilog file,
// instantiated in scc.v next to the stages, and loaded from the assembler's
// output.
// How: the routines are written in the class ISA (microcode/mul_microcode.asm)
// and built by the class assembler with make ucode, which writes
// testbenches/mul_microcode.mem. $readmemh loads that file. The layout is the
// same as the memory model, byte-addressed and big-endian. Reads have no
// clock. uaddr is the micro-PC from the microcode handler.

module microcode_rom #(
    parameter UCODE_FILE = "mul_microcode.mem"
) (
    input      [31:0] uaddr,  // micro-PC (byte address)
    output reg [31:0] uinst   // ROM word at uaddr
);

    reg [7:0] rom [0:1023];     // 1 KB, 256 instructions

    initial $readmemh(UCODE_FILE, rom);

    reg [9:0] a;                // byte address within the ROM

    always @(*) begin
        a     = uaddr[9:0];
        uinst = {rom[a], rom[a + 10'd1], rom[a + 10'd2], rom[a + 10'd3]};
    end

endmodule
