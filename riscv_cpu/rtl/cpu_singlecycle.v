// =============================================================
// cpu_singlecycle.v -- Top-level single-cycle RISC-V (RV32I subset) core
//
// Supports:
//   R-type : add, sub, and, or, xor, sll, srl, sra, slt, sltu
//   I-type : addi, andi, ori, xori, slti, sltiu, slli, srli, srai
//   Load   : lb, lh, lw, lbu, lhu
//   Store  : sb, sh, sw
//   Branch : beq, bne, blt, bge, bltu, bgeu
//
// Classic single-cycle datapath: every instruction fetches,
// decodes, executes, accesses memory, and writes back all within
// one clock cycle. PC, register file writes, and data memory
// writes are all synchronous to the same clock edge.
// =============================================================
module cpu_singlecycle #(
    parameter INIT_FILE = "program.hex"
)(
    input clk,
    input reset
);

    // ---------------- Program counter ----------------
    reg [31:0] pc;

    // ---------------- Fetch ----------------
    wire [31:0] instr;

    instr_mem #(.INIT_FILE(INIT_FILE)) imem (
        .addr(pc),
        .instr(instr)
    );

    // ---------------- Decode fields ----------------
    wire [6:0] opcode   = instr[6:0];
    wire [4:0] rd        = instr[11:7];
    wire [2:0] funct3    = instr[14:12];
    wire [4:0] rs1       = instr[19:15];
    wire [4:0] rs2       = instr[24:20];
    wire       funct7_5  = instr[30];
    wire       is_rtype  = opcode[5]; // distinguishes R-type (1) from I-type-ALU (0)

    // ---------------- Main control ----------------
    wire reg_write, alu_src, mem_write, mem_to_reg, branch;
    wire [1:0] alu_op;

    control_unit ctrl (
        .opcode(opcode),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .alu_op(alu_op)
    );

    // ---------------- Immediate generation ----------------
    wire [31:0] imm;
    imm_gen immgen (
        .instr(instr),
        .imm_out(imm)
    );

    // ---------------- Register file ----------------
    wire [31:0] rdata1, rdata2, wdata;
    register_file rf (
        .clk(clk),
        .reg_write(reg_write),
        .rs1(rs1), .rs2(rs2), .rd(rd),
        .write_data(wdata),
        .read_data1(rdata1),
        .read_data2(rdata2)
    );

    // ---------------- ALU control + ALU ----------------
    wire [3:0] alu_ctrl_sig;
    alu_control actrl (
        .alu_op(alu_op),
        .funct3(funct3),
        .funct7_5(funct7_5),
        .is_rtype(is_rtype),
        .alu_ctrl(alu_ctrl_sig)
    );

    wire [31:0] alu_b = alu_src ? imm : rdata2;
    wire [31:0] alu_result;
    wire zero, lt, ltu;

    alu alu0 (
        .a(rdata1),
        .b(alu_b),
        .alu_op(alu_ctrl_sig),
        .result(alu_result),
        .zero(zero),
        .less_than(lt),
        .less_than_u(ltu)
    );

    // ---------------- Data memory ----------------
    wire [31:0] mem_rdata;
    data_mem dmem (
        .clk(clk),
        .mem_write(mem_write),
        .addr(alu_result),   // base + offset, computed by the ALU
        .write_data(rdata2),
        .funct3(funct3),
        .read_data(mem_rdata)
    );

    // ---------------- Writeback mux ----------------
    assign wdata = mem_to_reg ? mem_rdata : alu_result;

    // ---------------- Branch resolution ----------------
    reg branch_taken;
    always @(*) begin
        case (funct3)
            3'b000:  branch_taken = branch &  zero;   // beq
            3'b001:  branch_taken = branch & ~zero;   // bne
            3'b100:  branch_taken = branch &  lt;     // blt
            3'b101:  branch_taken = branch & ~lt;     // bge
            3'b110:  branch_taken = branch &  ltu;    // bltu
            3'b111:  branch_taken = branch & ~ltu;    // bgeu
            default: branch_taken = 1'b0;
        endcase
    end

    wire [31:0] pc_plus4  = pc + 32'd4;
    wire [31:0] pc_branch = pc + imm;
    wire [31:0] pc_next   = branch_taken ? pc_branch : pc_plus4;

    // ---------------- PC register ----------------
    always @(posedge clk or posedge reset) begin
        if (reset)
            pc <= 32'd0;
        else
            pc <= pc_next;
    end

endmodule
