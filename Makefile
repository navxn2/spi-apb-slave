# Open-source simulation flow (Icarus Verilog). Tested with iverilog 12.
# Original sign-off flow used QuestaSim/Vivado (sim), Design Compiler (synth), SpyGlass (lint).
IVERILOG ?= iverilog
VVP      ?= vvp
BUILD    := build
RTL_ALL  := rtl/spi_top.v rtl/spi_apb_slave.v rtl/spi_baud_generator.v rtl/spi_slave_select.v rtl/shift_reg.v

.PHONY: all test wave clean shift_reg baud slave_select apb top

all test: shift_reg baud slave_select apb top
	@echo "All testbenches finished - check for PASS lines above."

$(BUILD):
	mkdir -p $(BUILD)

shift_reg: | $(BUILD)
	$(IVERILOG) -g2012 -o $(BUILD)/shift_reg.vvp tb/shift_reg_tb.v rtl/shift_reg.v
	cd $(BUILD) && $(VVP) shift_reg.vvp | grep -E "PASS|FAIL"

baud: | $(BUILD)
	$(IVERILOG) -g2012 -o $(BUILD)/baud.vvp tb/spi_baud_generator_tb.v rtl/spi_baud_generator.v
	cd $(BUILD) && $(VVP) baud.vvp | grep -E "PASS|FAIL"

slave_select: | $(BUILD)
	$(IVERILOG) -g2012 -o $(BUILD)/ss.vvp tb/spi_slave_select_tb.v rtl/spi_slave_select.v
	cd $(BUILD) && $(VVP) ss.vvp | grep -E "PASS|FAIL"

apb: | $(BUILD)
	$(IVERILOG) -g2012 -o $(BUILD)/apb.vvp tb/spi_apb_slave_tb.v rtl/spi_apb_slave.v
	cd $(BUILD) && $(VVP) apb.vvp | grep -E "PASS|FAIL"

top: | $(BUILD)
	$(IVERILOG) -g2012 -o $(BUILD)/top.vvp tb/spi_top_tb.v $(RTL_ALL)
	cd $(BUILD) && $(VVP) top.vvp | grep -E "PASS|FAIL"

# Writes build/spi_top.vcd - open with GTKWave or load into Vivado/Questa
wave: | $(BUILD)
	$(IVERILOG) -g2012 -o $(BUILD)/wave.vvp tb/spi_top_tb.v sim/dump_top.v $(RTL_ALL)
	cd $(BUILD) && $(VVP) wave.vvp | grep -E "PASS|FAIL"
	@echo "VCD written to $(BUILD)/spi_top.vcd"

clean:
	rm -rf $(BUILD)
