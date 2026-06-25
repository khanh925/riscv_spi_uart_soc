// uart_rx.v - UART receiver

`timescale 1ns/1ps

module uart_rx #(
    parameter CLKS_PER_BIT = 16
)(
    input  wire       clk,
    input  wire       rst_n,

    input  wire       rx,         // UART RX line

    output reg [7:0]  rx_data,
    output reg        rx_valid    // 1-clock pulse when one byte is received
);

    localparam S_IDLE      = 3'd0;
    localparam S_START_BIT = 3'd1;
    localparam S_DATA_BITS = 3'd2;
    localparam S_STOP_BIT  = 3'd3;
    localparam S_CLEANUP   = 3'd4;

    reg [2:0]  state;
    reg [15:0] clk_cnt;
    reg [2:0]  bit_index;
    reg [7:0]  rx_shift;

    reg        rx_sync1;
    reg        rx_sync2;

    // -------------------------------------------------
    // Synchronize RX input into system clock domain
    // -------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end

    // -------------------------------------------------
    // UART RX FSM
    // -------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state     <= S_IDLE;
            clk_cnt   <= 16'd0;
            bit_index <= 3'd0;
            rx_shift  <= 8'd0;
            rx_data   <= 8'd0;
            rx_valid  <= 1'b0;
        end else begin
            rx_valid <= 1'b0;

            case (state)

                S_IDLE: begin
                    clk_cnt   <= 16'd0;
                    bit_index <= 3'd0;

                    // Detect start bit, UART line goes low
                    if (rx_sync2 == 1'b0) begin
                        state <= S_START_BIT;
                    end
                end

                S_START_BIT: begin
                    // Wait until the middle of start bit
                    if (clk_cnt == ((CLKS_PER_BIT - 1) / 2)) begin
                        clk_cnt <= 16'd0;

                        if (rx_sync2 == 1'b0) begin
                            state <= S_DATA_BITS;
                        end else begin
                            state <= S_IDLE;
                        end
                    end else begin
                        clk_cnt <= clk_cnt + 16'd1;
                    end
                end

                S_DATA_BITS: begin
                    if (clk_cnt == CLKS_PER_BIT - 1) begin
                        clk_cnt  <= 16'd0;
                        rx_shift <= {rx_sync2, rx_shift[7:1]};

                        if (bit_index == 3'd7) begin
                            state <= S_STOP_BIT;
                        end else begin
                            bit_index <= bit_index + 3'd1;
                        end
                    end else begin
                        clk_cnt <= clk_cnt + 16'd1;
                    end
                end

                S_STOP_BIT: begin
                    if (clk_cnt == CLKS_PER_BIT - 1) begin
                        clk_cnt <= 16'd0;

                        if (rx_sync2 == 1'b1) begin
                            rx_data  <= rx_shift;
                            rx_valid <= 1'b1;
                        end

                        state <= S_CLEANUP;
                    end else begin
                        clk_cnt <= clk_cnt + 16'd1;
                    end
                end

                S_CLEANUP: begin
                    state <= S_IDLE;
                end

                default: begin
                    state <= S_IDLE;
                end

            endcase
        end
    end

endmodule
