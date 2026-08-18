// =============================================================
// register_file.v -- 32 x 32-bit general purpose register file
//
// Two combinational read ports (rs1, rs2), one synchronous write
// port (rd). x0 always reads as zero and writes to it are
// discarded, per the RISC-V spec.
// =============================================================
module register_file (
    input         clk,
    input         reg_write,
    input  [4:0]  rs1,
    input  [4:0]  rs2,
    input  [4:0]  rd,
    input  [31:0] write_data,

    output [31:0] read_data1,
    output [31:0] read_data2
);
    reg [31:0] regs [0:31];
    integer i;

    initial begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] = 32'd0;
    end

    assign read_data1 = (rs1 == 5'd0) ? 32'd0 : regs[rs1];
    assign read_data2 = (rs2 == 5'd0) ? 32'd0 : regs[rs2];

    always @(posedge clk) begin
        if (reg_write && rd != 5'd0)
            regs[rd] <= write_data;
    end

endmodule
