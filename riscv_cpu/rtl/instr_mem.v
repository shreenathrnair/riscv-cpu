// =============================================================
// instr_mem.v -- Instruction memory (ROM)
//
// Word-addressed instruction store, preloaded from a hex file
// via $readmemh. In this single-cycle design the read is purely
// combinational: whatever pc points to is available immediately.
// =============================================================
module instr_mem #(
    parameter MEM_WORDS = 64,
    parameter INIT_FILE = "program.hex"
)(
    input  [31:0] addr,   // byte address (word-aligned)
    output [31:0] instr
);
    reg [31:0] mem [0:MEM_WORDS-1];

    initial begin
        $readmemh(INIT_FILE, mem);
    end

    assign instr = mem[addr[31:2]];

endmodule
