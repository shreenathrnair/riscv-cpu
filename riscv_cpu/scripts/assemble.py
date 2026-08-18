#!/usr/bin/env python3
"""
Tiny hand-rolled RV32I assembler, just enough to encode the
instructions exercised by tb_cpu.v (R-type, I-type, Load, Store,
Branch) into a program.hex file for $readmemh.
"""

OP_RTYPE  = 0b0110011
OP_ITYPE  = 0b0010011
OP_LOAD   = 0b0000011
OP_STORE  = 0b0100011
OP_BRANCH = 0b1100011


def r_type(funct7, rs2, rs1, funct3, rd, opcode):
    return (funct7 << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (rd << 7) | opcode


def i_type(imm, rs1, funct3, rd, opcode):
    imm &= 0xFFF
    return (imm << 20) | (rs1 << 15) | (funct3 << 12) | (rd << 7) | opcode


def s_type(imm, rs2, rs1, funct3, opcode):
    imm &= 0xFFF
    imm_11_5 = (imm >> 5) & 0x7F
    imm_4_0 = imm & 0x1F
    return (imm_11_5 << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (imm_4_0 << 7) | opcode


def b_type(imm, rs2, rs1, funct3, opcode):
    imm &= 0x1FFF
    bit12 = (imm >> 12) & 1
    bit11 = (imm >> 11) & 1
    bits10_5 = (imm >> 5) & 0x3F
    bits4_1 = (imm >> 1) & 0xF
    return (bit12 << 31) | (bits10_5 << 25) | (rs2 << 20) | (rs1 << 15) | \
           (funct3 << 12) | (bits4_1 << 8) | (bit11 << 7) | opcode


def addi(rd, rs1, imm): return i_type(imm, rs1, 0b000, rd, OP_ITYPE)
def add_(rd, rs1, rs2): return r_type(0x00, rs2, rs1, 0b000, rd, OP_RTYPE)
def sub_(rd, rs1, rs2): return r_type(0x20, rs2, rs1, 0b000, rd, OP_RTYPE)
def and_(rd, rs1, rs2): return r_type(0x00, rs2, rs1, 0b111, rd, OP_RTYPE)
def or_(rd, rs1, rs2):  return r_type(0x00, rs2, rs1, 0b110, rd, OP_RTYPE)
def slt(rd, rs1, rs2):  return r_type(0x00, rs2, rs1, 0b010, rd, OP_RTYPE)
def lw(rd, rs1, imm):   return i_type(imm, rs1, 0b010, rd, OP_LOAD)
def lb(rd, rs1, imm):   return i_type(imm, rs1, 0b000, rd, OP_LOAD)
def lh(rd, rs1, imm):   return i_type(imm, rs1, 0b001, rd, OP_LOAD)
def sw(rs2, rs1, imm):  return s_type(imm, rs2, rs1, 0b010, OP_STORE)
def sb(rs2, rs1, imm):  return s_type(imm, rs2, rs1, 0b000, OP_STORE)
def sh(rs2, rs1, imm):  return s_type(imm, rs2, rs1, 0b001, OP_STORE)
def beq(rs1, rs2, imm): return b_type(imm, rs2, rs1, 0b000, OP_BRANCH)
def bne(rs1, rs2, imm): return b_type(imm, rs2, rs1, 0b001, OP_BRANCH)


# Register indices used below
x0, x1, x2, x3, x4, x5, x6, x7, x8, x9, x10, x11, x12, x13, x14 = range(15)

program = [
    addi(x1, x0, 5),      # 00: x1 = 5
    addi(x2, x0, 10),     # 04: x2 = 10
    add_(x3, x1, x2),     # 08: x3 = 15                (R-type)
    sw(x3, x0, 0),        # 0c: mem[0:4]   = x3 = 15    (Store)
    lw(x4, x0, 0),        # 10: x4 = mem[0:4] = 15      (Load)
    beq(x3, x4, 8),       # 14: x3==x4 -> branch +8, skip next   (Branch)
    addi(x5, x0, 99),     # 18: SKIPPED (x5 stays 0)
    addi(x6, x0, 7),      # 1c: branch target, x6 = 7
    sub_(x7, x3, x1),     # 20: x7 = 15 - 5 = 10        (R-type)
    and_(x8, x3, x2),     # 24: x8 = 15 & 10 = 10       (R-type)
    or_(x9, x1, x2),      # 28: x9 = 5 | 10 = 15        (R-type)
    slt(x10, x1, x2),     # 2c: x10 = (5 < 10) = 1      (R-type)
    bne(x1, x2, 8),       # 30: x1!=x2 -> branch +8, skip next   (Branch)
    addi(x11, x0, 55),    # 34: SKIPPED (x11 stays 0)
    addi(x12, x0, 3),     # 38: branch target, x12 = 3
    sb(x1, x0, 4),        # 3c: mem[4] = x1[7:0] = 5    (Store)
    lb(x13, x0, 4),       # 40: x13 = mem[4] sign-ext = 5   (Load)
    sh(x2, x0, 8),        # 44: mem[8:10] = x2 = 10     (Store)
    lh(x14, x0, 8),       # 48: x14 = mem[8:10] = 10    (Load)
]

with open("program.hex", "w") as f:
    for instr in program:
        f.write(f"{instr:08x}\n")

print(f"Wrote {len(program)} instructions to program.hex")
