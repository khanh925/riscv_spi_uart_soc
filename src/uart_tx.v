// uart_tx.v - UART transmitter

`timescale 1ns/1ps

module uart_tx #(
    parameter CLKS_PER_BIT = 16
)(
    input  wire       clk,
    input  wire       rst_n,

    input  wire       tx_start,   // 1-clock pulse
    input  wire [7:0] tx_data,

    output reg        tx,         // UART TX line
    output reg        tx_busy     // 1 when transmitter is busy
);

    localparam S_IDLE      = 3'd0;
    localparam S_START_BIT = 3'd1;
    localparam S_DATA_BITS = 3'd2;
    localparam S_STOP_BIT  = 3'd3;
    localparam S_CLEANUP   = 3'd4;

    reg [2:0]  state;
    reg [15:0] clk_cnt;
    reg [2:0]  bit_index;
    reg [7:0]  tx_shift;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state     <= S_IDLE;
            tx        <= 1'b1;
            tx_busy   <= 1'b0;
            clk_cnt   <= 16'd0;
            bit_index <= 3'd0;
            tx_shift  <= 8'd0;
        end else begin
            case (state)

                S_IDLE: begin
                    tx        <= 1'b1;
                    tx_busy   <= 1'b0;
                    clk_cnt   <= 16'd0;
                    bit_index <= 3'd0;

                    if (tx_start) begin
                        tx_shift <= tx_data;
                        tx_busy  <= 1'b1;
                        state    <= S_START_BIT;
                    end
                end

                S_START_BIT: begin
                    tx <= 1'b0;

                    if (clk_cnt == CLKS_PER_BIT - 1) begin
                        clk_cnt <= 16'd0;
                        state   <= S_DATA_BITS;
                    end else begin
                        clk_cnt <= clk_cnt + 16'd1;
                    end
                end

                S_DATA_BITS: begin
                    tx <= tx_shift[0];

                    if (clk_cnt == CLKS_PER_BIT - 1) begin
                        clk_cnt  <= 16'd0;
                        tx_shift <= tx_shift >> 1;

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
                    tx <= 1'b1;

                    if (clk_cnt == CLKS_PER_BIT - 1) begin
                        clk_cnt <= 16'd0;
                        state   <= S_CLEANUP;
                    end else begin
                        clk_cnt <= clk_cnt + 16'd1;
                    end
                end

                S_CLEANUP: begin
                    tx_busy <= 1'b0;
                    state   <= S_IDLE;
                end

                default: begin
                    state <= S_IDLE;
                end

            endcase
        end
    end

endmodule
