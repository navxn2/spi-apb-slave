// APB slave interface: registers, APB FSM, SPI mode FSM, flags, interrupt
module spi_apb_slave (
    input  wire       PCLK,
    input  wire       PRESET_n,
    input  wire [2:0] PADDR_i,
    input  wire       PWRITE_i,
    input  wire       PSEL_i,
    input  wire       PENABLE_i,
    input  wire [7:0] PWDATA_i,
    input  wire       ss_i,
    input  wire [7:0] miso_data_i,
    input  wire       receive_data_i,
    input  wire       tip_i,
    output reg  [7:0] PRDATA_o,
    output wire       PREADY_o,
    output wire       PSLVERR_o,
    output wire       mstr_o,
    output wire       cpol_o,
    output wire       cpha_o,
    output wire       lsbfe_o,
    output wire       spiswai_o,
    output wire [2:0] sppr_o,
    output wire [2:0] spr_o,
    output wire       spi_interrupt_request_o,
    output reg        send_data_o,
    output reg  [7:0] mosi_data_o,
    output reg  [1:0] spi_mode_o
);
    localparam [1:0] IDLE = 2'b00, SETUP = 2'b01, ENABLE = 2'b10;
    localparam [1:0] SPI_RUN = 2'b00, SPI_WAIT = 2'b01, SPI_STOP = 2'b10;
    localparam [7:0] CR2_MASK = 8'b0001_1011, BR_MASK = 8'b0111_0111;

    reg [1:0] state, next_state, next_mode;
    reg [7:0] SPI_CR_1, SPI_CR_2, SPI_BR, SPI_DR;
    reg       tx_pending;

    // APB FSM
    always @(posedge PCLK or negedge PRESET_n) begin
        if (!PRESET_n) state <= IDLE;
        else           state <= next_state;
    end

    always @(*) begin
        case (state)
            IDLE:    next_state = (PSEL_i && !PENABLE_i) ? SETUP : IDLE;
            SETUP:   next_state = !PSEL_i ? IDLE : (PENABLE_i ? ENABLE : SETUP);
            ENABLE:  next_state = PSEL_i ? SETUP : IDLE;
            default: next_state = IDLE;
        endcase
    end

    wire wr_enb = (state == ENABLE) && PWRITE_i;
    wire rd_enb = (state == ENABLE) && !PWRITE_i;

    assign PREADY_o  = (state == ENABLE);
    assign PSLVERR_o = (state == ENABLE) && !tip_i;   // exactly as the manual says

    // SPI mode FSM
    wire spe = SPI_CR_1[6];
    always @(posedge PCLK or negedge PRESET_n) begin
        if (!PRESET_n) spi_mode_o <= SPI_RUN;
        else           spi_mode_o <= next_mode;
    end

    always @(*) begin
        case (spi_mode_o)
            SPI_RUN:  next_mode = spe ? SPI_RUN : SPI_WAIT;
            SPI_WAIT: next_mode = spe ? SPI_RUN : (spiswai_o ? SPI_STOP : SPI_WAIT);
            SPI_STOP: next_mode = spe ? SPI_RUN : (spiswai_o ? SPI_STOP : SPI_WAIT);
            default:  next_mode = SPI_RUN;
        endcase
    end

    wire mode_ok = (spi_mode_o == SPI_RUN) || (spi_mode_o == SPI_WAIT);
    wire start   = tx_pending && mode_ok && mstr_o && !tip_i && !send_data_o &&
                   !(spiswai_o && spi_mode_o == SPI_WAIT);

    // Register writes, data register and transfer request
    wire dr_write = wr_enb && (PADDR_i == 3'b101);

    // Control, baud and mode registers
    always @(posedge PCLK or negedge PRESET_n) begin
        if (!PRESET_n) begin
            SPI_CR_1 <= 8'h04;
            SPI_CR_2 <= 8'h00;
            SPI_BR   <= 8'h00;
        end else if (wr_enb) begin
            case (PADDR_i)
                3'b000:  SPI_CR_1 <= PWDATA_i;
                3'b001:  SPI_CR_2 <= PWDATA_i & CR2_MASK;
                3'b010:  SPI_BR   <= PWDATA_i & BR_MASK;
                default: ;   // data, status and unused addresses are not handled here
            endcase
        end
    end

    // Transfer request to the shifter and slave select
    always @(posedge PCLK or negedge PRESET_n) begin
        if (!PRESET_n) begin
            send_data_o <= 1'b0;
            mosi_data_o <= 8'h00;
        end else begin
            send_data_o <= start;
            if (start) mosi_data_o <= SPI_DR;
        end
    end

    // Data register and pending flag: one priority chain, one assignment per path
    always @(posedge PCLK or negedge PRESET_n) begin
        if (!PRESET_n) begin
            SPI_DR     <= 8'h00;
            tx_pending <= 1'b0;
        end else if (dr_write) begin
            SPI_DR     <= PWDATA_i;
            tx_pending <= 1'b1;
        end else if (start) begin
            SPI_DR     <= 8'h00;
            tx_pending <= 1'b0;
        end else if (receive_data_i && mode_ok) begin
            SPI_DR     <= miso_data_i;
        end
    end

    // Control fields
    wire spie   = SPI_CR_1[7];
    wire sptie  = SPI_CR_1[5];
    wire ssoe   = SPI_CR_1[1];
    wire modfen = SPI_CR_2[4];
    assign mstr_o    = SPI_CR_1[4];
    assign cpol_o    = SPI_CR_1[3];
    assign cpha_o    = SPI_CR_1[2];
    assign lsbfe_o   = SPI_CR_1[0];
    assign spiswai_o = SPI_CR_2[1];
    assign sppr_o    = SPI_BR[6:4];
    assign spr_o     = SPI_BR[2:0];

    // Status flags and interrupt
    wire sptef = (SPI_DR == 8'h00);
    wire spif  = (SPI_DR != 8'h00);
    wire modf  = !ss_i && mstr_o && modfen && !ssoe;
    wire [7:0] SPI_SR = {spif, 1'b0, sptef, modf, 4'b0000};

    assign spi_interrupt_request_o =
        (!spie && !sptie) ? 1'b0 :
        ( spie && !sptie) ? (spif || modf) :
        (!spie &&  sptie) ? sptef :
                            (spif || sptef || modf);

    // Read path
    always @(*) begin
        PRDATA_o = 8'h00;
        if (rd_enb) begin
            case (PADDR_i)
                3'b000:  PRDATA_o = SPI_CR_1;
                3'b001:  PRDATA_o = SPI_CR_2;
                3'b010:  PRDATA_o = SPI_BR;
                3'b011:  PRDATA_o = SPI_SR;
                3'b101:  PRDATA_o = SPI_DR;
                default: PRDATA_o = 8'h00;
            endcase
        end
    end
endmodule