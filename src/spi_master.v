// spi_master.v - Simple SPI Master, Mode 0, 8-bit

`timescale 1ns/1ps

module spi_master #(
    parameter DATA_WIDTH = 8
)(
    input  wire               clk,
    input  wire               rst_n,

    // Memory-mapped CPU interface
    input  wire               cs,
    input  wire               we,
    input  wire [1:0]         addr,
    input  wire [31:0]        wdata,
    output reg  [31:0]        rdata,

    // SPI interface
    output reg                sclk,
    output reg                mosi,
    input  wire               miso,
    output reg                cs_n
);

    // -------------------------------------------------
    // Register address map
    // -------------------------------------------------
    localparam ADDR_CTRL   = 2'b00;
    localparam ADDR_STATUS = 2'b01;
    localparam ADDR_TX     = 2'b10;
    localparam ADDR_RX     = 2'b11;

    // -------------------------------------------------
    // Control and status registers
    // -------------------------------------------------
    reg        ctrl_enable;       // CTRL[0]
    reg [7:0]  clk_divider;       // CTRL[23:16]

    reg        busy;              // STATUS[0]
    reg        done;              // STATUS[1]

    reg [DATA_WIDTH-1:0] tx_data;
    reg [DATA_WIDTH-1:0] rx_data;

    reg [DATA_WIDTH-1:0] shift_tx;
    reg [DATA_WIDTH-1:0] shift_rx;

    reg [15:0] clk_cnt;
    reg [3:0]  bit_cnt;

    reg start_pulse;

    // -------------------------------------------------
    // FSM states
    // -------------------------------------------------
    localparam ST_IDLE     = 2'd0;
    localparam ST_TRANSFER = 2'd1;
    localparam ST_CLEANUP  = 2'd2;

    reg [1:0] state;

    // -------------------------------------------------
    // Bus write logic
    // -------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ctrl_enable <= 1'b0;
            clk_divider <= 8'd9;
            tx_data     <= {DATA_WIDTH{1'b0}};
            start_pulse <= 1'b0;
        end else begin
            start_pulse <= 1'b0;

            if (cs && we) begin
                case (addr)
                    ADDR_CTRL: begin
                        ctrl_enable <= wdata[0];
                        clk_divider <= wdata[23:16];

                        if (wdata[8]) begin
                            start_pulse <= 1'b1;
                        end
                    end

                    ADDR_TX: begin
                        tx_data <= wdata[DATA_WIDTH-1:0];
                    end

                    default: begin
                    end
                endcase
            end
        end
    end

    // -------------------------------------------------
    // Bus read logic
    // -------------------------------------------------
    always @(*) begin
        rdata = 32'h0000_0000;

        if (cs && !we) begin
            case (addr)
                ADDR_CTRL: begin
                    rdata[0]     = ctrl_enable;
                    rdata[23:16] = clk_divider;
                end

                ADDR_STATUS: begin
                    rdata[0] = busy;
                    rdata[1] = done;
                end

                ADDR_TX: begin
                    rdata[DATA_WIDTH-1:0] = tx_data;
                end

                ADDR_RX: begin
                    rdata[DATA_WIDTH-1:0] = rx_data;
                end

                default: begin
                    rdata = 32'h0000_0000;
                end
            endcase
        end
    end

    // -------------------------------------------------
    // SPI FSM
    // Mode 0: CPOL = 0, CPHA = 0
    // -------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state    <= ST_IDLE;
            busy     <= 1'b0;
            done     <= 1'b0;
            cs_n     <= 1'b1;
            sclk     <= 1'b0;
            mosi     <= 1'b0;
            clk_cnt  <= 16'd0;
            bit_cnt  <= 4'd0;
            shift_tx <= {DATA_WIDTH{1'b0}};
            shift_rx <= {DATA_WIDTH{1'b0}};
            rx_data  <= {DATA_WIDTH{1'b0}};
        end else begin

            // Clear DONE when CPU reads STATUS register
            if (cs && !we && (addr == ADDR_STATUS)) begin
                done <= 1'b0;
            end

            case (state)

                ST_IDLE: begin
                    busy    <= 1'b0;
                    cs_n    <= 1'b1;
                    sclk    <= 1'b0;
                    clk_cnt <= 16'd0;
                    bit_cnt <= 4'd7;

                    if (ctrl_enable && start_pulse) begin
                        busy     <= 1'b1;
                        cs_n     <= 1'b0;
                        shift_tx <= tx_data;
                        shift_rx <= {DATA_WIDTH{1'b0}};
                        bit_cnt  <= 4'd7;
                        mosi     <= tx_data[DATA_WIDTH-1];
                        done     <= 1'b0;
                        state    <= ST_TRANSFER;
                    end
                end

                ST_TRANSFER: begin
                    if (clk_cnt >= {8'd0, clk_divider}) begin
                        clk_cnt <= 16'd0;
                        sclk    <= ~sclk;

                        if (sclk == 1'b0) begin
                            // Rising edge: sample MISO
                            shift_rx <= {shift_rx[DATA_WIDTH-2:0], miso};

                            if (bit_cnt == 4'd0) begin
                                state <= ST_CLEANUP;
                            end else begin
                                bit_cnt <= bit_cnt - 4'd1;
                            end
                        end else begin
                            // Falling edge: shift TX and update MOSI
                            shift_tx <= {shift_tx[DATA_WIDTH-2:0], 1'b0};
                            mosi     <= shift_tx[DATA_WIDTH-2];
                        end
                    end else begin
                        clk_cnt <= clk_cnt + 16'd1;
                    end
                end

                ST_CLEANUP: begin
                    cs_n    <= 1'b1;
                    sclk    <= 1'b0;
                    busy    <= 1'b0;
                    rx_data <= shift_rx;
                    done    <= 1'b1;
                    state   <= ST_IDLE;
                end

                default: begin
                    state <= ST_IDLE;
                end

            endcase
        end
    end

endmodule
