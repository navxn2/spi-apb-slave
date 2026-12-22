`timescale 1ns/1ps
module spi_slave_select_tb;
    reg PCLK = 0, PRESET_n = 0, mstr_i = 1, spiswai_i = 0, send_data_i = 0;
    reg [1:0] spi_mode_i = 0;
    reg [11:0] div = 4;
    wire receive_data_o, ss_o, tip_o;
    integer errors = 0, low, pulses;

    spi_slave_select dut (.PCLK(PCLK), .PRESET_n(PRESET_n), .mstr_i(mstr_i),
        .spiswai_i(spiswai_i), .spi_mode_i(spi_mode_i), .send_data_i(send_data_i),
        .BaudRateDivisor_i(div), .receive_data_o(receive_data_o), .ss_o(ss_o), .tip_o(tip_o));

    always #5 PCLK = ~PCLK;

    task transfer(input [11:0] d, input integer expected);
        integer i;
        begin
            @(negedge PCLK) div = d; send_data_i = 1;
            @(negedge PCLK) send_data_i = 0;
            low = 0; pulses = 0;
            for (i = 0; i < 8*d + 6; i = i + 1) begin
                if (!ss_o) low = low + 1;
                if (receive_data_o) pulses = pulses + 1;
                if (tip_o !== ~ss_o) errors = errors + 1;
                @(negedge PCLK);
            end
            if (low !== expected || pulses !== (expected != 0)) begin
                errors = errors + 1;
                $display("FAIL div=%0d low=%0d pulses=%0d", d, low, pulses);
            end
        end
    endtask

    initial begin
        repeat (2) @(negedge PCLK);
        PRESET_n = 1;
        transfer(4, 32);
        transfer(8, 64);
        spi_mode_i = 1; transfer(6, 48);                 // wait mode, clock allowed
        spiswai_i = 1;  transfer(4, 0);                  // wait mode, stopped
        spiswai_i = 0; spi_mode_i = 2; transfer(4, 0);   // stop mode
        spi_mode_i = 0; mstr_i = 0; transfer(4, 0);      // not master
        if (errors == 0) $display("PASS: Slave Select");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
