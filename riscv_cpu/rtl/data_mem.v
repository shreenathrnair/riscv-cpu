// =============================================================
// data_mem.v -- Data memory
//
// Byte-addressable RAM. Supports byte / halfword / word loads
// (with correct sign or zero extension) and stores, selected by
// funct3, matching the RV32I load/store encoding:
//
//   funct3   load meaning        store meaning
//   000      LB  (sign-ext byte)  SB
//   001      LH  (sign-ext half)  SH
//   010      LW                   SW
//   100      LBU (zero-ext byte)  --
//   101      LHU (zero-ext half)  --
//
// Little-endian byte ordering, same as real RISC-V.
// =============================================================
module data_mem #(
    parameter MEM_BYTES = 256
)(
    input         clk,
    input         mem_write,
    input  [31:0] addr,
    input  [31:0] write_data,
    input  [2:0]  funct3,

    output [31:0] read_data
);
    reg [7:0] mem [0:MEM_BYTES-1];
    integer i;

    initial begin
        for (i = 0; i < MEM_BYTES; i = i + 1)
            mem[i] = 8'd0;
    end

    // ---- synchronous write ----
    always @(posedge clk) begin
        if (mem_write) begin
            case (funct3)
                3'b000: begin // SB
                    mem[addr] <= write_data[7:0];
                end
                3'b001: begin // SH
                    mem[addr]     <= write_data[7:0];
                    mem[addr + 1] <= write_data[15:8];
                end
                3'b010: begin // SW
                    mem[addr]     <= write_data[7:0];
                    mem[addr + 1] <= write_data[15:8];
                    mem[addr + 2] <= write_data[23:16];
                    mem[addr + 3] <= write_data[31:24];
                end
                default: ; // no-op for unrecognized size
            endcase
        end
    end

    // ---- combinational read ----
    reg [31:0] read_data_r;
    always @(*) begin
        case (funct3)
            3'b000:  read_data_r = {{24{mem[addr][7]}}, mem[addr]};                    // LB
            3'b001:  read_data_r = {{16{mem[addr+1][7]}}, mem[addr+1], mem[addr]};     // LH
            3'b010:  read_data_r = {mem[addr+3], mem[addr+2], mem[addr+1], mem[addr]}; // LW
            3'b100:  read_data_r = {24'd0, mem[addr]};                                 // LBU
            3'b101:  read_data_r = {16'd0, mem[addr+1], mem[addr]};                    // LHU
            default: read_data_r = 32'd0;
        endcase
    end
    assign read_data = read_data_r;

endmodule
