
`timescale 1ns/1ps

module spi_baud_generator_tb;

    reg PCLK = 0;
    always #5 PCLK = ~PCLK;

    reg PRESET_n = 0;
    reg spiswai_i = 0;
    reg cpol_i = 0;
    reg cpha_i = 0;
    reg ss_i = 1;

    reg [1:0] spi_mode_i = 0;
    reg [2:0] sppr_i = 0;
    reg [2:0] spr_i = 0;

    wire sclk_o;
    wire miso_receive_sclk_o;
    wire miso_receive_sclk0_o;
    wire mosi_send_sclk_o;
    wire mosi_send_sclk0_o;
    wire [11:0] BaudRateDivisor_o;

    integer errors = 0;
    integer a, b, m, k, h;

    reg oldclk;
    reg expected_mr;
    reg expected_ms;

    // Instantiate DUT
    spi_baud_generator dut (
        .PCLK(PCLK),
        .PRESET_n(PRESET_n),
        .spi_mode_i(spi_mode_i),
        .spiswai_i(spiswai_i),
        .sppr_i(sppr_i),
        .spr_i(spr_i),
        .cpol_i(cpol_i),
        .cpha_i(cpha_i),
        .ss_i(ss_i),
        .sclk_o(sclk_o),
        .miso_receive_sclk_o(miso_receive_sclk_o),
        .miso_receive_sclk0_o(miso_receive_sclk0_o),
        .mosi_send_sclk_o(mosi_send_sclk_o),
        .mosi_send_sclk0_o(mosi_send_sclk0_o),
        .BaudRateDivisor_o(BaudRateDivisor_o)
    );

    // Self-checking task
    task check;
        input condition;
        begin
            if (condition !== 1'b1)
            begin
                errors = errors + 1;

                $display("FAIL: Time=%0t Mode=%0d Divisor=%0d",
                         $time, m, BaudRateDivisor_o);
            end
        end
    endtask

    initial
    begin
        // Generate VCD file
        $dumpfile("baud.vcd");
        $dumpvars(0, spi_baud_generator_tb);

        m = 0;
        k = 0;

        // Reset
        repeat (2) @(negedge PCLK);

        check(sclk_o == 1'b0);

        PRESET_n = 1;

        // TEST 1: All 64 baud rate configurations
        $display("Testing all baud rate divisors");

        for (a = 0; a < 8; a = a + 1)
        begin
            for (b = 0; b < 8; b = b + 1)
            begin
                sppr_i = a;
                spr_i = b;

                #1;

                check(BaudRateDivisor_o ==
                      ((a + 1) << (b + 1)));
            end
        end

        // TEST 2: All four SPI modes
        // Test divisors 2, 4 and 8
        for (m = 0; m < 4; m = m + 1)
        begin
            for (b = 0; b < 3; b = b + 1)
            begin
                @(negedge PCLK);

                ss_i = 1;
                cpol_i = m / 2;
                cpha_i = m % 2;

                sppr_i = 0;
                spr_i = b;

                @(posedge PCLK);
                #1;

                // Check idle clock
                check(sclk_o == cpol_i);

                check({miso_receive_sclk_o,
                       miso_receive_sclk0_o,
                       mosi_send_sclk_o,
                       mosi_send_sclk0_o} == 4'b0000);

                @(negedge PCLK);

                ss_i = 0;
                h = BaudRateDivisor_o / 2;

                $display("Testing Mode=%0d Divisor=%0d",
                         m, BaudRateDivisor_o);

                // Check eight complete SCLK cycles
                for (k = 0; k < 16*h; k = k + 1)
                begin
                    oldclk = sclk_o;

                    // Calculate expected receive flag
                    expected_mr =
                        (k % h == h - 1) &&
                        (oldclk == (cpol_i != cpha_i));

                    // Calculate expected transmit flag
                    expected_ms =
                        (k % h == ((h > 1) ? h-2 : 0)) &&
                        (oldclk == (cpol_i == cpha_i));

                    @(posedge PCLK);
                    #1;

                    // Check serial clock
                    check(sclk_o ==
                          (oldclk ^ (k % h == h-1)));

                    // Check MISO receive flags
                    check(miso_receive_sclk_o ==
                          (expected_mr &&
                           (cpol_i == cpha_i)));

                    check(miso_receive_sclk0_o ==
                          (expected_mr &&
                           (cpol_i != cpha_i)));

                    // Check MOSI send flags
                    check(mosi_send_sclk_o ==
                          (expected_ms &&
                           (cpol_i == cpha_i)));

                    check(mosi_send_sclk0_o ==
                          (expected_ms &&
                           (cpol_i != cpha_i)));

                    @(negedge PCLK);
                end
            end
        end

        // TEST 3: Wait mode
        $display("Testing SPI wait mode");

        ss_i = 1;
        spi_mode_i = 2'b01;
        spiswai_i = 0;
        spr_i = 0;

        @(posedge PCLK);
        #1;

        check(sclk_o == cpol_i);

        @(negedge PCLK);
        ss_i = 0;

        @(posedge PCLK);
        #1;

        // Clock should toggle in permitted wait mode
        check(sclk_o != cpol_i);

        @(negedge PCLK);
        spiswai_i = 1;

        repeat (3)
        begin
            @(posedge PCLK);
            #1;

            check(sclk_o == cpol_i);

            check({miso_receive_sclk_o,
                   miso_receive_sclk0_o,
                   mosi_send_sclk_o,
                   mosi_send_sclk0_o} == 4'b0000);
        end

        // TEST 4: Stop mode
        $display("Testing SPI stop mode");

        @(negedge PCLK);

        spiswai_i = 0;
        spi_mode_i = 2'b10;

        repeat (3)
        begin
            @(posedge PCLK);
            #1;

            check(sclk_o == cpol_i);

            check({miso_receive_sclk_o,
                   miso_receive_sclk0_o,
                   mosi_send_sclk_o,
                   mosi_send_sclk0_o} == 4'b0000);
        end

        // Final result
        $display("--------------------------------");

        if (errors == 0)
            $display("PASS: Baud Generator");
        else
            $display("FAIL: Total errors = %0d", errors);

        $display("--------------------------------");

        $finish;
    end

endmodule
