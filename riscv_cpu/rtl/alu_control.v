// =============================================================
// alu_control.v -- ALU operation decoder
//
// Takes the coarse 2-bit ALUOp from the main control unit plus
// funct3 / funct7[5] from the instruction itself and produces
// the 4-bit operation select the ALU understands.
//
//   alu_op = 00 -> loads/stores address calc      -> ADD
//   alu_op = 01 -> branch compare                  -> SUB
//   alu_op = 10 -> R-type / I-type ALU instruction -> decode funct3/funct7
//
// is_rtype (opcode[5]) is needed because R-type funct3=000 uses
// funct7[5] to pick ADD vs SUB, but I-type ADDI's top immediate
// bit is NOT a funct7 field -- it's just the immediate's sign,
// so ADDI must always mean ADD.
// =============================================================
module alu_control (
    input  [1:0] alu_op,
    input  [2:0] funct3,
    input        funct7_5,
    input        is_rtype,
    output [3:0] alu_ctrl
);
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLL  = 4'b0101;
    localparam ALU_SRL  = 4'b0110;
    localparam ALU_SRA  = 4'b0111;
    localparam ALU_SLT  = 4'b1000;
    localparam ALU_SLTU = 4'b1001;

    reg [3:0] ctrl;

    always @(*) begin
        case (alu_op)
            2'b00: ctrl = ALU_ADD;   // lw/sw/lb/sb/lh/sh address = base + offset
            2'b01: ctrl = ALU_SUB;   // beq/bne use the zero flag from a-b

            2'b10: begin
                case (funct3)
                    3'b000:  ctrl = (is_rtype && funct7_5) ? ALU_SUB : ALU_ADD; // add/sub/addi
                    3'b001:  ctrl = ALU_SLL;                                     // sll/slli
                    3'b010:  ctrl = ALU_SLT;                                     // slt/slti
                    3'b011:  ctrl = ALU_SLTU;                                    // sltu/sltiu
                    3'b100:  ctrl = ALU_XOR;                                     // xor/xori
                    3'b101:  ctrl = funct7_5 ? ALU_SRA : ALU_SRL;                // srl/sra/srli/srai
                    3'b110:  ctrl = ALU_OR;                                      // or/ori
                    3'b111:  ctrl = ALU_AND;                                     // and/andi
                    default: ctrl = ALU_ADD;
                endcase
            end

            default: ctrl = ALU_ADD;
        endcase
    end

    assign alu_ctrl = ctrl;
endmodule
