
`timescale 1ns/1ps

module shift_reg_tb;

    reg PCLK;
    reg PRESET_n;
    reg ss_i;
    reg send_data_i;

    reg lsbfe_i;
    reg cpha_i;
    reg cpol_i;

    reg miso_receive_sclk_i;
    reg miso_receive_sclk0_i;
    reg mosi_send_sclk_i;
    reg mosi_send_sclk0_i;

    reg [7:0] data_mosi_i;
    reg miso_i;
    reg receive_data_i;

    wire mosi_o;
    wire [7:0] data_miso_o;

    reg [7:0] incoming_data;

    integer i;
    integer mode;
    integer order;
    integer index;
    integer errors;

    shift_reg dut (
        .PCLK(PCLK),
        .PRESET_n(PRESET_n),
        .ss_i(ss_i),
        .send_data_i(send_data_i),
        .lsbfe_i(lsbfe_i),
        .cpha_i(cpha_i),
        .cpol_i(cpol_i),
        .miso_receive_sclk_i(miso_receive_sclk_i),
        .miso_receive_sclk0_i(miso_receive_sclk0_i),
        .mosi_send_sclk_i(mosi_send_sclk_i),
        .mosi_send_sclk0_i(mosi_send_sclk0_i),
        .data_mosi_i(data_mosi_i),
        .miso_i(miso_i),
        .receive_data_i(receive_data_i),
        .mosi_o(mosi_o),
        .data_miso_o(data_miso_o)
    );

    initial PCLK = 0;
    always #5 PCLK = ~PCLK;

    // Generate one transmission pulse
    task transmit_bit;
    begin
        @(negedge PCLK);

        if (cpol_i == cpha_i)
            mosi_send_sclk_i = 1;
        else
            mosi_send_sclk0_i = 1;

        @(posedge PCLK);
        #1;

        @(negedge PCLK);

        mosi_send_sclk_i = 0;
        mosi_send_sclk0_i = 0;
    end
    endtask

    // Generate one reception pulse
    task receive_bit;
        input bit_value;
    begin
        @(negedge PCLK);

        miso_i = bit_value;

        if (cpol_i == cpha_i)
            miso_receive_sclk_i = 1;
        else
            miso_receive_sclk0_i = 1;

        @(posedge PCLK);
        #1;

        @(negedge PCLK);

        miso_receive_sclk_i = 0;
        miso_receive_sclk0_i = 0;
    end
    endtask

    initial
    begin
        $dumpfile("shift.vcd");
        $dumpvars(0, shift_reg_tb);

        PRESET_n = 0;
        ss_i = 1;
        send_data_i = 0;

        lsbfe_i = 0;
        cpha_i = 0;
        cpol_i = 0;

        miso_receive_sclk_i = 0;
        miso_receive_sclk0_i = 0;
        mosi_send_sclk_i = 0;
        mosi_send_sclk0_i = 0;

        miso_i = 0;
        receive_data_i = 0;

        data_mosi_i = 8'hA6;
        incoming_data = 8'h93;

        errors = 0;

        #20;
        PRESET_n = 1;

        // Test all four SPI modes
        for (mode = 0; mode < 4; mode = mode + 1)
        begin
            // Test MSB-first and LSB-first
            for (order = 0; order < 2; order = order + 1)
            begin
                @(negedge PCLK);

                cpol_i = mode[1];
                cpha_i = mode[0];
                lsbfe_i = order[0];

                ss_i = 1;
                send_data_i = 1;

                @(negedge PCLK);

                send_data_i = 0;
                ss_i = 0;

                $display("Testing mode=%0d LSBFE=%b",
                         mode, lsbfe_i);

                for (i = 0; i < 8; i = i + 1)
                begin
                    if (lsbfe_i)
                        index = i;
                    else
                        index = 7 - i;

                    // First bit already loaded for CPHA=0
                    if (cpha_i || i != 0)
                        transmit_bit;

                    if (mosi_o !== data_mosi_i[index])
                    begin
                        errors = errors + 1;
                        $display("MOSI ERROR at bit %0d", i);
                    end

                    receive_bit(incoming_data[index]);
                end

                ss_i = 1;
                receive_data_i = 1;

                #1;

                $display("Received data = %h",
                         data_miso_o);

                if (data_miso_o !== incoming_data)
                begin
                    errors = errors + 1;
                    $display("MISO ERROR");
                end
                else
                    $display("Reception successful");

                #19;
                receive_data_i = 0;
            end
        end

        if (errors == 0)
            $display("PASS: Shift Register");
        else
            $display("FAIL: %0d errors", errors);

        $finish;
    end

endmodule
