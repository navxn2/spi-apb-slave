###################################################################

# Created by write_sdc on Sun Dec 20 13:07:03 2026

###################################################################
set sdc_version 2.2

set_units -time ns -resistance kOhm -capacitance pF -voltage V -current mA
create_clock [get_ports PCLK]  -name clk  -period 10  -waveform {0 5}
set_input_delay -clock clk  2  [get_ports PRESET_n]
set_input_delay -clock clk  2  [get_ports {PADDR_i[2]}]
set_input_delay -clock clk  2  [get_ports {PADDR_i[1]}]
set_input_delay -clock clk  2  [get_ports {PADDR_i[0]}]
set_input_delay -clock clk  2  [get_ports PWRITE_i]
set_input_delay -clock clk  2  [get_ports PSEL_i]
set_input_delay -clock clk  2  [get_ports PENABLE_i]
set_input_delay -clock clk  2  [get_ports {PWDATA_i[7]}]
set_input_delay -clock clk  2  [get_ports {PWDATA_i[6]}]
set_input_delay -clock clk  2  [get_ports {PWDATA_i[5]}]
set_input_delay -clock clk  2  [get_ports {PWDATA_i[4]}]
set_input_delay -clock clk  2  [get_ports {PWDATA_i[3]}]
set_input_delay -clock clk  2  [get_ports {PWDATA_i[2]}]
set_input_delay -clock clk  2  [get_ports {PWDATA_i[1]}]
set_input_delay -clock clk  2  [get_ports {PWDATA_i[0]}]
set_input_delay -clock clk  2  [get_ports miso_i]
set_output_delay -clock clk  2  [get_ports {PRDATA_o[7]}]
set_output_delay -clock clk  2  [get_ports {PRDATA_o[6]}]
set_output_delay -clock clk  2  [get_ports {PRDATA_o[5]}]
set_output_delay -clock clk  2  [get_ports {PRDATA_o[4]}]
set_output_delay -clock clk  2  [get_ports {PRDATA_o[3]}]
set_output_delay -clock clk  2  [get_ports {PRDATA_o[2]}]
set_output_delay -clock clk  2  [get_ports {PRDATA_o[1]}]
set_output_delay -clock clk  2  [get_ports {PRDATA_o[0]}]
set_output_delay -clock clk  2  [get_ports PREADY_o]
set_output_delay -clock clk  2  [get_ports PSLVERR_o]
set_output_delay -clock clk  2  [get_ports ss_o]
set_output_delay -clock clk  2  [get_ports sclk_o]
set_output_delay -clock clk  2  [get_ports mosi_o]
set_output_delay -clock clk  2  [get_ports spi_interrupt_request_o]
