// =============================================================
// tb_cpu.v -- Testbench for cpu_singlecycle
//
// Loads sim/program.hex (see scripts/assemble.py for the source
// program) into instruction memory, runs the core for enough
// cycles to complete it, then checks the final register file
// contents against expected values covering every instruction
// class: R-type, I-type, Load, Store, and Branch.
// =============================================================
`timescale 1ns/1ps

module tb_cpu;

    reg clk = 0;
    reg reset = 1;

    cpu_singlecycle #(.INIT_FILE("program.hex")) dut (
        .clk(clk),
        .reset(reset)
    );

    // 10ns period clock
    always #5 clk = ~clk;

    integer errors = 0;

    task check_reg(input [4:0] idx, input [31:0] expected, input [23*8:1] name);
        begin
            if (dut.rf.regs[idx] !== expected) begin
                $display("FAIL: %0s (x%0d) = %0d, expected %0d", name, idx, dut.rf.regs[idx], expected);
                errors = errors + 1;
            end else begin
                $display("PASS: %0s (x%0d) = %0d", name, idx, dut.rf.regs[idx]);
            end
        end
    endtask

    initial begin
        reset = 1;
        @(negedge clk);
        reset = 0;

        // Run enough cycles for the whole 19-instruction program.
        repeat (25) @(negedge clk);

        $display("---- Register check ----");
        check_reg(1,  32'd5,  "x1  addi");
        check_reg(2,  32'd10, "x2  addi");
        check_reg(3,  32'd15, "x3  add");
        check_reg(4,  32'd15, "x4  lw");
        check_reg(5,  32'd0,  "x5  skipped-by-beq");
        check_reg(6,  32'd7,  "x6  beq-target");
        check_reg(7,  32'd10, "x7  sub");
        check_reg(8,  32'd10, "x8  and");
        check_reg(9,  32'd15, "x9  or");
        check_reg(10, 32'd1,  "x10 slt");
        check_reg(11, 32'd0,  "x11 skipped-by-bne");
        check_reg(12, 32'd3,  "x12 bne-target");
        check_reg(13, 32'd5,  "x13 lb");
        check_reg(14, 32'd10, "x14 lh");

        if (errors == 0)
            $display("\nALL TESTS PASSED");
        else
            $display("\n%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
