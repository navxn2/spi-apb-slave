// Waveform dump helper: compiled together with spi_top_tb to write a VCD.
// Usage: see `make wave`.
module dump_top;
  initial begin
    $dumpfile("spi_top.vcd");
    $dumpvars(0, spi_top_tb);
  end
endmodule
