set LIB "/home/cad/eda/SYNOPSYS/Design_compiler/syn/X-2025.06/doc/syn/dv_tutorial/risc_design/libs/core_typ.db"
set_app_var target_library $LIB
set_app_var link_library   "* $LIB"
define_design_lib WORK -path ./dc_work

analyze -format verilog {shift_reg.v spi_baud_generator.v spi_slave_select.v spi_apb_slave.v spi_top.v}
elaborate spi_top
current_design spi_top
link
uniquify
check_design

create_clock -name clk -period 10 [get_ports PCLK]
set_input_delay  2 -clock clk [remove_from_collection [all_inputs] [get_ports PCLK]]
set_output_delay 2 -clock clk [all_outputs]

compile_ultra

report_area   > reports/area.rpt
report_timing > reports/timing.rpt
report_power  > reports/power.rpt
report_qor    > reports/qor.rpt

change_names -rules verilog -hierarchy
write -format verilog -hierarchy -output results/spi_top_netlist.v
write_sdc results/spi_top.sdc
write -format ddc -hierarchy -output results/spi_top.ddc
exit
