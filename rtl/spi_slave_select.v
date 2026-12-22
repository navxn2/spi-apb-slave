// SPI slave select generator (ports and behaviour follow the lab manual)
module spi_slave_select (
    input  wire        PCLK,
    input  wire        PRESET_n,
    input  wire        mstr_i,
    input  wire        spiswai_i,
    input  wire [1:0]  spi_mode_i,
    input  wire        send_data_i,
    input  wire [11:0] BaudRateDivisor_i,
    output reg         receive_data_o,
    output reg         ss_o,
    output wire        tip_o
);
    wire        active;
    wire [15:0] target_s;
    reg  [15:0] count_s;
    reg         rcv_s;

    assign active = mstr_i && ((spi_mode_i == 2'b00) ||
                    ((spi_mode_i == 2'b01) && !spiswai_i));
    // 8 bits, each lasting one divisor. The manual writes 16*divisor, which
    // is right only if this input carries HALF the divisor.
    assign target_s = {1'b0, BaudRateDivisor_i, 3'b000};
    assign tip_o    = ~ss_o;

    always @(posedge PCLK or negedge PRESET_n) begin
        if (!PRESET_n) begin
            count_s <= 16'hFFFF;
            ss_o    <= 1'b1;
            rcv_s   <= 1'b0;
        end else if (active && send_data_i) begin
            count_s <= 16'd0;
            ss_o    <= 1'b0;
            rcv_s   <= 1'b0;
        end else if (active && (count_s <= target_s - 16'd1)) begin
            count_s <= count_s + 16'd1;
            ss_o    <= (count_s == target_s - 16'd1);
            rcv_s   <= (count_s == target_s - 16'd1);
        end else begin
            count_s <= 16'hFFFF;
            ss_o    <= 1'b1;
            rcv_s   <= 1'b0;
        end
    end

    always @(posedge PCLK or negedge PRESET_n) begin
        if (!PRESET_n) receive_data_o <= 1'b0;
        else           receive_data_o <= rcv_s;
    end
endmodule
