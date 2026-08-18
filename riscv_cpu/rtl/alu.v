// =============================================================
// alu.v -- Arithmetic Logic Unit
//
// Performs the core arithmetic/logic operation selected by
// alu_op (produced by alu_control.v). Also exposes zero /
// less_than / less_than_u flags unconditionally so the branch
// comparator in the top-level datapath can use them for any
// branch type, regardless of which op the ALU is doing.
// =============================================================
module alu (
    input  [31:0] a,
    input  [31:0] b,
    input  [3:0]  alu_op,

    output [31:0] result,
    output        zero,        // (a == b) i.e. (a - b == 0)
    output        less_than,   // signed   a <  b
    output        less_than_u  // unsigned a <  b
);

    // ALU operation encoding (matches alu_control.v)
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

    reg [31:0] result_r;

    always @(*) begin
        case (alu_op)
            ALU_ADD : result_r = a + b;
            ALU_SUB : result_r = a - b;
            ALU_AND : result_r = a & b;
            ALU_OR  : result_r = a | b;
            ALU_XOR : result_r = a ^ b;
            ALU_SLL : result_r = a << b[4:0];
            ALU_SRL : result_r = a >> b[4:0];
            ALU_SRA : result_r = $signed(a) >>> b[4:0];
            ALU_SLT : result_r = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            ALU_SLTU: result_r = (a < b) ? 32'd1 : 32'd0;
            default : result_r = 32'd0;
        endcase
    end

    assign result     = result_r;
    assign zero       = ((a - b) == 32'd0);
    assign less_than  = ($signed(a) < $signed(b));
    assign less_than_u= (a < b);

endmodule
