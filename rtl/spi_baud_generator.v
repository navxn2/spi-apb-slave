
module spi_baud_generator (
    input wire PCLK,
    input wire PRESET_n,
    input wire [1:0] spi_mode_i,
    input wire spiswai_i,
    input wire [2:0] sppr_i,
    input wire [2:0] spr_i,
    input wire cpol_i,
    input wire cpha_i,
    input wire ss_i,
    output wire sclk_o,
    output reg miso_receive_sclk_o,
    output reg miso_receive_sclk0_o,
    output reg mosi_send_sclk_o,
    output reg mosi_send_sclk0_o,
    output wire [11:0] BaudRateDivisor_o
);
    // SPI operating modes
    localparam [1:0] SPI_RUN  = 2'b00;
    localparam [1:0] SPI_WAIT = 2'b01;
    // Internal signals
    reg [11:0] count_s;
    reg phase_s;
    wire active;
    wire [11:0] half_period;
    wire [11:0] send_count;
    // Enable clock generation
    assign active = !ss_i &&
                ((spi_mode_i == SPI_RUN) ||
                 ((spi_mode_i == SPI_WAIT) && !spiswai_i));
// Baud rate divisor calculation
    assign BaudRateDivisor_o =
        ({9'b0, sppr_i} + 12'd1) <<
        ({1'b0, spr_i} + 4'd1);
    // Half period of serial clock
    assign half_period = BaudRateDivisor_o >> 1;
    // MOSI transmission flag timing
    assign send_count =
        (half_period > 12'd1) ?
        half_period - 12'd2 : 12'd0;
    // Clock polarity selection
    assign sclk_o = cpol_i ^ phase_s;
    always @(posedge PCLK or negedge PRESET_n)
    begin
        if (!PRESET_n)
        begin
            count_s <= 12'd0;
            phase_s <= 1'b0;
            miso_receive_sclk_o  <= 1'b0;
            miso_receive_sclk0_o <= 1'b0;
            mosi_send_sclk_o     <= 1'b0;
            mosi_send_sclk0_o    <= 1'b0;
        end
        else
        begin
            // Default flag values
            miso_receive_sclk_o  <= 1'b0;
            miso_receive_sclk0_o <= 1'b0;
            mosi_send_sclk_o     <= 1'b0;
            mosi_send_sclk0_o    <= 1'b0;
            if (active)
            begin
                // Generate divided serial clock
                if (count_s == half_period - 12'd1)
                begin
                    count_s <= 12'd0;
                    phase_s <= ~phase_s;
                    // MISO sampling on rising edge
                    if ((cpol_i == cpha_i) && !sclk_o)
                        miso_receive_sclk_o <= 1'b1;
                    // MISO sampling on falling edge
                    if ((cpol_i != cpha_i) && sclk_o)
                        miso_receive_sclk0_o <= 1'b1;
                end
                else
                    count_s <= count_s + 12'd1;
                // Generate MOSI transmission flags
                if (count_s == send_count)
                begin
                    if ((cpol_i == cpha_i) && sclk_o)
                        mosi_send_sclk_o <= 1'b1;
                    if ((cpol_i != cpha_i) && !sclk_o)
                        mosi_send_sclk0_o <= 1'b1;
                end
            end
            else
            begin
                count_s <= 12'd0;
                phase_s <= 1'b0;
            end
        end
    end
endmodule
