// Top level: APB-interfaced SPI master
module spi_top (
    input  wire       PCLK,
    input  wire       PRESET_n,
    input  wire [2:0] PADDR_i,
    input  wire       PWRITE_i,
    input  wire       PSEL_i,
    input  wire       PENABLE_i,
    input  wire [7:0] PWDATA_i,
    input  wire       miso_i,
    output wire [7:0] PRDATA_o,
    output wire       PREADY_o,
    output wire       PSLVERR_o,
    output wire       ss_o,
    output wire       sclk_o,
    output wire       mosi_o,
    output wire       spi_interrupt_request_o
);
    wire        mstr, cpol, cpha, lsbfe, spiswai;
    wire        send_data, receive_data, tip;
    wire [2:0]  sppr, spr;
    wire [1:0]  spi_mode;
    wire [7:0]  mosi_data, miso_data;
    wire [11:0] divisor;
    wire        rx_sclk, rx_sclk0, tx_sclk, tx_sclk0;

    spi_apb_slave u_apb (
        .PCLK(PCLK), .PRESET_n(PRESET_n), .PADDR_i(PADDR_i), .PWRITE_i(PWRITE_i),
        .PSEL_i(PSEL_i), .PENABLE_i(PENABLE_i), .PWDATA_i(PWDATA_i), .ss_i(ss_o),
        .miso_data_i(miso_data), .receive_data_i(receive_data), .tip_i(tip),
        .PRDATA_o(PRDATA_o), .PREADY_o(PREADY_o), .PSLVERR_o(PSLVERR_o),
        .mstr_o(mstr), .cpol_o(cpol), .cpha_o(cpha), .lsbfe_o(lsbfe),
        .spiswai_o(spiswai), .sppr_o(sppr), .spr_o(spr),
        .spi_interrupt_request_o(spi_interrupt_request_o),
        .send_data_o(send_data), .mosi_data_o(mosi_data), .spi_mode_o(spi_mode));

    spi_baud_generator u_baud (
        .PCLK(PCLK), .PRESET_n(PRESET_n), .spi_mode_i(spi_mode), .spiswai_i(spiswai),
        .sppr_i(sppr), .spr_i(spr), .cpol_i(cpol), .cpha_i(cpha), .ss_i(ss_o),
        .sclk_o(sclk_o), .miso_receive_sclk_o(rx_sclk), .miso_receive_sclk0_o(rx_sclk0),
        .mosi_send_sclk_o(tx_sclk), .mosi_send_sclk0_o(tx_sclk0),
        .BaudRateDivisor_o(divisor));

    spi_slave_select u_ss (
        .PCLK(PCLK), .PRESET_n(PRESET_n), .mstr_i(mstr), .spiswai_i(spiswai),
        .spi_mode_i(spi_mode), .send_data_i(send_data), .BaudRateDivisor_i(divisor),
        .receive_data_o(receive_data), .ss_o(ss_o), .tip_o(tip));

    shift_reg u_shift (
        .PCLK(PCLK), .PRESET_n(PRESET_n), .ss_i(ss_o), .send_data_i(send_data),
        .lsbfe_i(lsbfe), .cpha_i(cpha), .cpol_i(cpol),
        .miso_receive_sclk_i(rx_sclk), .miso_receive_sclk0_i(rx_sclk0),
        .mosi_send_sclk_i(tx_sclk), .mosi_send_sclk0_i(tx_sclk0),
        .data_mosi_i(mosi_data), .miso_i(miso_i), .receive_data_i(receive_data),
        .mosi_o(mosi_o), .data_miso_o(miso_data));
endmodule
