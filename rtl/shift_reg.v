
module shift_reg (
    input wire PCLK,
    input wire PRESET_n,
    input wire ss_i,
    input wire send_data_i,
    input wire lsbfe_i,
    input wire cpha_i,
    input wire cpol_i,
    input wire miso_receive_sclk_i,
    input wire miso_receive_sclk0_i,
    input wire mosi_send_sclk_i,
    input wire mosi_send_sclk0_i,
    input wire [7:0] data_mosi_i,
    input wire miso_i,
    input wire receive_data_i,
    output reg mosi_o,
    output wire [7:0] data_miso_o
);
    reg [7:0] shift_register;
    reg [7:0] temp_reg;
    reg [3:0] tx_count;
    reg [3:0] rx_count;
    wire tx_flag;
    wire rx_flag;
    wire [2:0] tx_index;
    wire [2:0] rx_index;
    assign tx_flag =
        (cpol_i == cpha_i) ?
        mosi_send_sclk_i : mosi_send_sclk0_i;
    assign rx_flag =
        (cpol_i == cpha_i) ?
        miso_receive_sclk_i : miso_receive_sclk0_i;
    assign tx_index =
        lsbfe_i ? tx_count[2:0] :
        (3'd7 - tx_count[2:0]);
    assign rx_index =
        lsbfe_i ? rx_count[2:0] :
        (3'd7 - rx_count[2:0]);
    assign data_miso_o =
        receive_data_i ? temp_reg : 8'b0;
    always @(posedge PCLK or negedge PRESET_n)
    begin
        if (!PRESET_n)
        begin
            shift_register <= 8'b0;
            temp_reg <= 8'b0;
            tx_count <= 4'd0;
            rx_count <= 4'd0;
            mosi_o <= 1'b0;
        end
        else
        begin
            // Load parallel transmission data
            if (send_data_i)
            begin
                shift_register <= data_mosi_i;
                tx_count <= cpha_i ? 4'd0 : 4'd1;
                rx_count <= 4'd0;
                temp_reg <= 8'b0;
                // Preload first bit for CPHA = 0
                if (!cpha_i)
                    mosi_o <= lsbfe_i ?
                              data_mosi_i[0] :
                              data_mosi_i[7];
                else
                    mosi_o <= 1'b0;
            end
            // Flags pulse only during a transfer. The last MISO flag can be
// used one PCLK after ss rises, so reception is not gated by ss_i.
else
begin
// Parallel to serial conversion
                if (!ss_i && tx_flag && tx_count < 4'd8)
                begin
                    mosi_o <= shift_register[tx_index];
                    tx_count <= tx_count + 4'd1;
                end
                // Serial to parallel conversion
                if (rx_flag && rx_count < 4'd8)
                begin
                    temp_reg[rx_index] <= miso_i;
                    rx_count <= rx_count + 4'd1;
                end
            end
        end
    end
endmodule
