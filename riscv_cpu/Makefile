RTL = rtl/alu.v rtl/alu_control.v rtl/control_unit.v rtl/imm_gen.v \
      rtl/register_file.v rtl/instr_mem.v rtl/data_mem.v rtl/cpu_singlecycle.v
TB  = tb/tb_cpu.v

.PHONY: all assemble sim clean

all: assemble sim

# Re-assemble sim/program.hex from scripts/assemble.py
assemble:
	cd sim && python3 ../scripts/assemble.py

# Compile RTL + testbench and run the simulation
sim:
	cd sim && iverilog -g2012 -o sim.out $(addprefix ../,$(RTL)) $(addprefix ../,$(TB)) && vvp sim.out

clean:
	rm -f sim/sim.out sim/*.vcd
