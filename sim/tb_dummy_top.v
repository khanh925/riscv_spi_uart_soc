// ============================================================
// tb_dummy_top.v
// Testbench for 5-stage RISC-V SoC with SPI and UART
// - Clock: 100 MHz
// - Reset: active-low
// - SPI loopback: MOSI -> MISO
// - UART loopback: TX -> RX
// - Logs PC every cycle
// ============================================================

`timescale 1ns/1ps

module tb_dummy_top;

    // --------------------------------------------------------
    // Clock and reset
    // --------------------------------------------------------
    reg clk;
    reg rst_n;

    reg [31:0] cycle;

    // --------------------------------------------------------
    // Debug signals
    // --------------------------------------------------------
    wire [31:0] dbg_pc;

    // --------------------------------------------------------
    // SPI interface, loopback
    // --------------------------------------------------------
    wire spi_sclk;
    wire spi_mosi;
    wire spi_miso;
    wire spi_cs_n;

    assign spi_miso = spi_mosi;

    // --------------------------------------------------------
    // UART interface, loopback
    // --------------------------------------------------------
    wire uart_tx;
    wire uart_rx;

    assign uart_rx = uart_tx;

    // --------------------------------------------------------
    // DUT
    // --------------------------------------------------------
    dummy_top dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .dbg_pc   (dbg_pc),

        .spi_sclk (spi_sclk),
        .spi_mosi (spi_mosi),
        .spi_miso (spi_miso),
        .spi_cs_n (spi_cs_n),

        .uart_tx  (uart_tx),
        .uart_rx  (uart_rx)
    );

    // --------------------------------------------------------
    // Clock generation: 10 ns period = 100 MHz
    // --------------------------------------------------------
    initial begin
        clk = 1'b0;
    end

    always #5 clk = ~clk;

    // --------------------------------------------------------
    // Reset and waveform dump
    // --------------------------------------------------------
    initial begin
        $display("===== DUMMY TOP TEST START =====");

        $dumpfile("tb_dummy_top.vcd");
        $dumpvars(0, tb_dummy_top);

        rst_n = 1'b0;
        cycle = 32'd0;

        $display("=== Apply reset ===");
        repeat (5) @(posedge clk);

        rst_n = 1'b1;
        $display("=== Release reset ===");
    end

    // --------------------------------------------------------
    // Main monitor
    // --------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cycle <= 32'd0;
        end else begin
            cycle <= cycle + 32'd1;

            $display("[%0t] cycle=%0d, PC=0x%08h, spi_cs_n=%b, spi_sclk=%b, uart_tx=%b",
                     $time, cycle + 32'd1, dbg_pc, spi_cs_n, spi_sclk, uart_tx);

            if (^dbg_pc === 1'bx) begin
                $display("FAIL: PC became X at time %0t, cycle=%0d", $time, cycle + 32'd1);
                $finish;
            end

            if (cycle + 32'd1 == 32'd5000) begin
                $display("===== DUMMY TOP TEST FINISHED AFTER %0d CYCLES =====", cycle + 32'd1);
                $finish;
            end
        end
    end

endmodule
