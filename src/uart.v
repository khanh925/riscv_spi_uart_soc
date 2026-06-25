// uart.v - Full UART module
// Combines UART transmitter and UART receiver.

`timescale 1ns/1ps

module uart #(
    parameter integer CLKS_PER_BIT = 4
)(
    input  wire       clk,
    input  wire       rst_n,

    // TX interface
    input  wire [7:0] tx_data,
    input  wire       tx_start,
    output wire       tx_busy,
    output wire       tx,

    // RX interface
    input  wire       rx,
    output wire [7:0] rx_data,
    output wire       rx_valid
);

    // -------------------------------------------------
    // UART transmitter
    // -------------------------------------------------
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) u_tx (
        .clk      (clk),
        .rst_n    (rst_n),
        .tx_start (tx_start),
        .tx_data  (tx_data),
        .tx        (tx),
        .tx_busy   (tx_busy)
    );

    // -------------------------------------------------
    // UART receiver
    // -------------------------------------------------
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) u_rx (
        .clk      (clk),
        .rst_n    (rst_n),
        .rx       (rx),
        .rx_data  (rx_data),
        .rx_valid (rx_valid)
    );

endmodule
