// uart_mm.v - Memory-mapped UART peripheral wrapper
// Wraps UART TX/RX core and exposes a simple 32-bit memory-mapped interface.

`timescale 1ns/1ps

module uart_mm #(
    parameter integer CLKS_PER_BIT = 4
)(
    input  wire        clk,
    input  wire        rst_n,

    // Memory-mapped bus interface
    input  wire        cs,
    input  wire        we,
    input  wire [1:0]  addr,
    input  wire [31:0] wdata,
    output reg  [31:0] rdata,

    // UART pins
    output wire        tx,
    input  wire        rx
);

    // -------------------------------------------------
    // Register address map
    // -------------------------------------------------
    localparam ADDR_CTRL   = 2'b00;
    localparam ADDR_STATUS = 2'b01;
    localparam ADDR_TXDATA = 2'b10;
    localparam ADDR_RXDATA = 2'b11;

    // -------------------------------------------------
    // TX path
    // -------------------------------------------------
    reg  [7:0] tx_data_reg;
    reg        tx_start_pulse;
    wire       tx_busy;

    // -------------------------------------------------
    // RX path
    // -------------------------------------------------
    wire [7:0] rx_data_wire;
    wire       rx_valid_wire;

    reg  [7:0] rx_data_reg;
    reg        rx_valid_flag;

    // -------------------------------------------------
    // UART core
    // -------------------------------------------------
    uart #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) u_uart (
        .clk      (clk),
        .rst_n    (rst_n),

        .tx_data  (tx_data_reg),
        .tx_start (tx_start_pulse),
        .tx_busy  (tx_busy),
        .tx       (tx),

        .rx       (rx),
        .rx_data  (rx_data_wire),
        .rx_valid (rx_valid_wire)
    );

    // -------------------------------------------------
    // RX data and sticky valid flag
    // -------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_data_reg   <= 8'd0;
            rx_valid_flag <= 1'b0;
        end else begin
            if (rx_valid_wire) begin
                rx_data_reg   <= rx_data_wire;
                rx_valid_flag <= 1'b1;
            end

            if (cs && we && (addr == ADDR_CTRL) && wdata[1]) begin
                rx_valid_flag <= 1'b0;
            end
        end
    end

    // -------------------------------------------------
    // Bus write logic
    // -------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_data_reg    <= 8'd0;
            tx_start_pulse <= 1'b0;
        end else begin
            tx_start_pulse <= 1'b0;

            if (cs && we) begin
                case (addr)
                    ADDR_CTRL: begin
                        if (wdata[0]) begin
                            tx_start_pulse <= 1'b1;
                        end
                    end

                    ADDR_TXDATA: begin
                        tx_data_reg <= wdata[7:0];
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
                    rdata = 32'h0000_0000;
                end

                ADDR_STATUS: begin
                    rdata[0] = tx_busy;
                    rdata[1] = rx_valid_flag;
                end

                ADDR_TXDATA: begin
                    rdata[7:0] = tx_data_reg;
                end

                ADDR_RXDATA: begin
                    rdata[7:0] = rx_data_reg;
                end

                default: begin
                    rdata = 32'h0000_0000;
                end
            endcase
        end
    end

endmodule
