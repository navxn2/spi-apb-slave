`timescale 1ns/1ps
// Full-chip test: APB master on one side, a simple SPI slave model on the other
module spi_top_tb;
    reg PCLK = 0, PRESET_n = 0, PWRITE = 0, PSEL = 0, PENABLE = 0;
    reg [2:0] PADDR = 0;
    reg [7:0] PWDATA = 0;
    reg miso = 0;
    wire [7:0] PRDATA;
    wire PREADY, PSLVERR, ss, sclk, mosi, irq;

    spi_top dut (.PCLK(PCLK), .PRESET_n(PRESET_n), .PADDR_i(PADDR), .PWRITE_i(PWRITE),
        .PSEL_i(PSEL), .PENABLE_i(PENABLE), .PWDATA_i(PWDATA), .miso_i(miso),
        .PRDATA_o(PRDATA), .PREADY_o(PREADY), .PSLVERR_o(PSLVERR), .ss_o(ss),
        .sclk_o(sclk), .mosi_o(mosi), .spi_interrupt_request_o(irq));

    always #5 PCLK = ~PCLK;

    integer errors = 0, edges, ti, ri, mode, lsb, b, low;
    reg busy = 0, cpol, cpha, lsbfe;
    reg [7:0] slave_tx, slave_rx, rd;
    time t_mosi, t_sample;

    function integer pos(input integer i);
        pos = lsbfe ? i : 7 - i;
    endfunction

    // SPI slave model
    always @(negedge ss) begin
        busy = 1; edges = 0; ti = 0; ri = 0; slave_rx = 0;
        if (!cpha) begin miso = slave_tx[pos(0)]; ti = 1; end
    end
    always @(posedge sclk or negedge sclk) if (busy) begin
        edges = edges + 1;
        if (sclk == (cpol == cpha)) begin          // sampling edge
            t_sample = $time;
            slave_rx[pos(ri)] = mosi; ri = ri + 1;
        end else if (ti < 8) begin                 // driving edge
            miso <= slave_tx[pos(ti)]; ti = ti + 1;
        end
        if (edges == 16) busy = 0;
    end
    // MOSI must never change at the same instant the slave samples it
    always @(mosi) t_mosi = $time;
    always @(negedge PCLK) begin
        if (busy && t_sample != 0 && t_sample == t_mosi) begin
            errors = errors + 1; t_sample = 0;
            $display("FAIL: MOSI changed on sampling edge at %0t", t_mosi);
        end
        if (!ss) low = low + 1;
    end

    task check(input ok, input [8*32-1:0] msg);
        if (ok !== 1'b1) begin errors = errors + 1; $display("FAIL: %0s (t=%0t)", msg, $time); end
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

    task expect_reg(input [2:0] a, input [7:0] v);
        begin
            apb(0, a, 0);
            if (rd !== v) begin errors = errors + 1; $display("FAIL: reg %0d = %h, expected %h", a, rd, v); end
        end
    endtask

    task run_transfer(input [7:0] br, input integer divisor, input [7:0] tx, input [7:0] rx);
        begin
            apb(1, 0, {1'b0, 1'b1, 1'b0, 1'b1, cpol, cpha, 1'b0, lsbfe});
            apb(1, 2, br);
            slave_tx = rx; low = 0;
            apb(1, 5, tx);
            repeat (8*divisor + 10) @(negedge PCLK);
            check(ss, "ss returns high");
            check(sclk == cpol, "sclk idles at cpol");
            check(edges == 16, "16 sclk edges");
            check(low == 8*divisor, "ss low for 8 x divisor");
            check(slave_rx == tx, "slave received master byte");
            expect_reg(5, rx);
        end
    endtask

    initial begin
        repeat (3) @(negedge PCLK);
        PRESET_n = 1;
        // Reset values and masks
        expect_reg(0, 8'h04); expect_reg(1, 8'h00); expect_reg(2, 8'h00);
        expect_reg(3, 8'h20); expect_reg(5, 8'h00);
        apb(1, 1, 8'hFF); expect_reg(1, 8'h1B);
        apb(1, 2, 8'hFF); expect_reg(2, 8'h77);
        apb(1, 3, 8'hFF); expect_reg(5, 8'h00);
        apb(1, 1, 8'h00);
        // Four modes, both bit orders, three divisors
        for (mode = 0; mode < 4; mode = mode + 1)
          for (lsb = 0; lsb < 2; lsb = lsb + 1) begin
              cpol = mode[1]; cpha = mode[0]; lsbfe = lsb[0];
              run_transfer(8'h01, 4, 8'hA6, 8'h93);
              run_transfer(8'h20, 6, 8'h5C, 8'hC5);
              run_transfer(8'h02, 8, 8'h01, 8'h80);
          end
        // Interrupts
        apb(1, 0, 8'h80); check(irq, "SPIE raises irq while data waits in DR");
        apb(1, 0, 8'h00); check(!irq, "irq off");
        // Stop mode: SPE=0 and SPISWAI=1 means no transfer
        apb(1, 1, 8'h02); apb(1, 0, 8'h10); repeat (4) @(negedge PCLK);
        apb(1, 5, 8'h55); repeat (60) @(negedge PCLK);
        check(ss, "no transfer in stop mode");
        if (errors == 0) $display("PASS: SPI top, all tests");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
