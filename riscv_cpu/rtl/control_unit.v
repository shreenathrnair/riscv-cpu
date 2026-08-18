// =============================================================
// control_unit.v -- Main (opcode-level) control logic block
//
// Decodes the 7-bit opcode field and produces the control
// signals that steer the rest of the single-cycle datapath.
// =============================================================
module control_unit (
    input  [6:0] opcode,

    output       reg_write,   // write ALU/mem result back to register file
    output       alu_src,     // 0: ALU operand B = reg rs2 ; 1: = immediate
    output       mem_write,   // assert data memory write
    output       mem_to_reg,  // 0: writeback = ALU result ; 1: = memory read data
    output       branch,      // this is a branch instruction
    output [1:0] alu_op       // coarse op class, refined by alu_control.v
);
    localparam OP_RTYPE  = 7'b0110011;
    localparam OP_ITYPE  = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;

    reg reg_write_r, alu_src_r, mem_write_r, mem_to_reg_r, branch_r;
    reg [1:0] alu_op_r;

    always @(*) begin
        // Safe defaults: an unrecognized opcode behaves like a NOP
        // (doesn't write registers or memory, doesn't branch).
        reg_write_r  = 1'b0;
        alu_src_r    = 1'b0;
        mem_write_r  = 1'b0;
        mem_to_reg_r = 1'b0;
        branch_r     = 1'b0;
        alu_op_r     = 2'b00;

        case (opcode)
            OP_RTYPE: begin
                reg_write_r = 1'b1;
                alu_src_r   = 1'b0;   // operand B = rs2
                alu_op_r    = 2'b10;
            end

            OP_ITYPE: begin
                reg_write_r = 1'b1;
                alu_src_r   = 1'b1;   // operand B = immediate
                alu_op_r    = 2'b10;
            end

            OP_LOAD: begin
                reg_write_r  = 1'b1;
                alu_src_r    = 1'b1;  // address = rs1 + offset
                mem_to_reg_r = 1'b1;
                alu_op_r     = 2'b00;
            end

            OP_STORE: begin
                alu_src_r   = 1'b1;   // address = rs1 + offset
                mem_write_r = 1'b1;
                alu_op_r    = 2'b00;
            end

            OP_BRANCH: begin
                alu_src_r = 1'b0;     // compare rs1 vs rs2 directly
                branch_r  = 1'b1;
                alu_op_r  = 2'b01;
            end

            default: ; // keep safe defaults above
        endcase
    end

    assign reg_write  = reg_write_r;
    assign alu_src    = alu_src_r;
    assign mem_write  = mem_write_r;
    assign mem_to_reg = mem_to_reg_r;
    assign branch     = branch_r;
    assign alu_op     = alu_op_r;

endmodule
