// =============================================================
// imm_gen.v -- Immediate generator
//
// Extracts and sign-extends the immediate field out of the raw
// instruction word, depending on which instruction format it is
// (I / S / B). R-type instructions have no immediate.
// =============================================================
module imm_gen (
    input  [31:0] instr,
    output [31:0] imm_out
);
    wire [6:0] opcode = instr[6:0];
    reg [31:0] imm;

    always @(*) begin
        case (opcode)
            7'b0000011, // Load  (I-type)
            7'b0010011: // ALU immediate (I-type)
                imm = {{20{instr[31]}}, instr[31:20]};

            7'b0100011: // Store (S-type)
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            7'b1100011: // Branch (B-type) -- note bit 0 is always 0
                imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};

            default:
                imm = 32'd0;
        endcase
    end

    assign imm_out = imm;
endmodule
