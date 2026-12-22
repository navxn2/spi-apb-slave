`timescale 1ns/1ps
module spi_apb_slave_tb;
    reg PCLK = 0, PRESET_n = 0, PWRITE = 0, PSEL = 0, PENABLE = 0;
    reg ss = 1, receive_data = 0, tip = 0;
    reg [2:0] PADDR = 0;
    reg [7:0] PWDATA = 0, miso_data = 0;
    wire [7:0] PRDATA, mosi_data;
    wire PREADY, PSLVERR, mstr, cpol, cpha, lsbfe, spiswai, irq, send_data;
    wire [2:0] sppr, spr;
    wire [1:0] spi_mode;
    reg [7:0] rd, sent;
    integer errors = 0;

    spi_apb_slave dut (.PCLK(PCLK), .PRESET_n(PRESET_n), .PADDR_i(PADDR), .PWRITE_i(PWRITE),
        .PSEL_i(PSEL), .PENABLE_i(PENABLE), .PWDATA_i(PWDATA), .ss_i(ss),
        .miso_data_i(miso_data), .receive_data_i(receive_data), .tip_i(tip),
        .PRDATA_o(PRDATA), .PREADY_o(PREADY), .PSLVERR_o(PSLVERR), .mstr_o(mstr),
        .cpol_o(cpol), .cpha_o(cpha), .lsbfe_o(lsbfe), .spiswai_o(spiswai),
        .sppr_o(sppr), .spr_o(spr), .spi_interrupt_request_o(irq),
        .send_data_o(send_data), .mosi_data_o(mosi_data), .spi_mode_o(spi_mode));

    always #5 PCLK = ~PCLK;
    always @(posedge PCLK) if (send_data) sent <= mosi_data;

    task check(input ok, input [8*24-1:0] msg);
        if (ok !== 1'b1) begin errors = errors + 1; $display("FAIL: %0s", msg); end
    endtask

    task apb(input wr, input [2:0] a, input [7:0] d);
        begin
            @(negedge PCLK) PSEL = 1; PENABLE = 0; PWRITE = wr; PADDR = a; PWDATA = d;
            @(negedge PCLK) PENABLE = 1;
            while (!PREADY) @(negedge PCLK);
            rd = PRDATA;
            @(negedge PCLK) PSEL = 0; PENABLE = 0;
        end
    endtask

    initial begin
        repeat (2) @(negedge PCLK);
        PRESET_n = 1;
        apb(0, 0, 0); check(rd == 8'h04, "CR1 reset");
        apb(0, 3, 0); check(rd == 8'h20, "SR reset");
        apb(1, 0, 8'h5B); apb(0, 0, 0); check(rd == 8'h5B, "CR1 write");
        check(mstr && cpol && !cpha && lsbfe, "CR1 decode");
        apb(1, 2, 8'hFF); check(sppr == 3'd7 && spr == 3'd7, "BR decode");
        apb(1, 5, 8'hA6); repeat (3) @(negedge PCLK);
        check(sent == 8'hA6, "byte sent to shifter");
        @(negedge PCLK) miso_data = 8'h93; receive_data = 1;
        @(negedge PCLK) receive_data = 0; miso_data = 0;
        apb(0, 5, 0); check(rd == 8'h93, "received byte in DR");
        apb(1, 0, 8'h10); apb(1, 1, 8'h10);
        ss = 0; @(negedge PCLK); apb(0, 3, 0); check(rd[4], "MODF set");
        ss = 1;
        apb(1, 0, 8'h00); apb(1, 1, 8'h02); repeat (3) @(negedge PCLK);
        check(spi_mode == 2'b10, "stop mode");
        apb(1, 1, 8'h00); repeat (2) @(negedge PCLK);
        check(spi_mode == 2'b01, "wait mode");
        apb(1, 0, 8'h40); repeat (2) @(negedge PCLK);
        check(spi_mode == 2'b00, "run mode");
        if (errors == 0) $display("PASS: APB Slave");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
