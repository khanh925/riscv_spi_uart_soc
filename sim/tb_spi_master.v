`timescale 1ns/1ps

module tb_spi_master;

    reg clk;
    reg rst_n;

    reg        cs;
    reg        we;
    reg [1:0]  addr;
    reg [31:0] wdata;
    wire [31:0] rdata;

    wire sclk;
    wire mosi;
    wire miso;
    wire cs_n;

    assign miso = mosi;   // loopback test

    spi_master dut (
        .clk   (clk),
        .rst_n (rst_n),

        .cs    (cs),
        .we    (we),
        .addr  (addr),
        .wdata (wdata),
        .rdata (rdata),

        .sclk  (sclk),
        .mosi  (mosi),
        .miso  (miso),
        .cs_n  (cs_n)
    );

    always #5 clk = ~clk;

    // -------------------------------------------------
    // Timeout protection
    // -------------------------------------------------
    initial begin
        #20000;
        $display("FAIL: SPI test timeout, done was not asserted.");
        $finish;
    end

    // -------------------------------------------------
    // Main test
    // -------------------------------------------------
    initial begin
        $display("===== SPI MASTER TEST START =====");

        $dumpfile("tb_spi_master.vcd");
        $dumpvars(0, tb_spi_master);

        clk   = 1'b0;
        rst_n = 1'b0;

        cs    = 1'b0;
        we    = 1'b0;
        addr  = 2'b00;
        wdata = 32'h0000_0000;

        // Reset
        #20;
        rst_n = 1'b1;

        // -------------------------------------------------
        // Write TX_DATA = 0xA5
        // -------------------------------------------------
        @(posedge clk);
        cs    = 1'b1;
        we    = 1'b1;
        addr  = 2'b10;              // TX register
        wdata = 32'h0000_00A5;

        @(posedge clk);
        cs    = 1'b0;
        we    = 1'b0;
        addr  = 2'b00;
        wdata = 32'h0000_0000;

        // -------------------------------------------------
        // CTRL: enable=1, start=1, clk_div=4
        // bit0      = enable
        // bit8      = start
        // bits23:16 = clk_divider
        // -------------------------------------------------
        @(posedge clk);
        cs    = 1'b1;
        we    = 1'b1;
        addr  = 2'b00;              // CTRL register
        wdata = 32'h0004_0101;

        @(posedge clk);
        cs    = 1'b0;
        we    = 1'b0;
        addr  = 2'b00;
        wdata = 32'h0000_0000;

        // -------------------------------------------------
        // Wait until SPI transfer is done
        // -------------------------------------------------
        wait (dut.done == 1'b1);

        $display("INFO: SPI done asserted at time %0t", $time);

        // -------------------------------------------------
        // Read RX_DATA
        // -------------------------------------------------
        @(posedge clk);
        cs   = 1'b1;
        we   = 1'b0;
        addr = 2'b11;               // RX register

        #1;
        $display("SPI RX = 0x%02h", rdata[7:0]);

        if (rdata[7:0] !== 8'hA5) begin
            $display("FAIL: Expected RX_DATA = 0xA5, got 0x%02h", rdata[7:0]);
            $finish;
        end else begin
            $display("PASS: RX_DATA loopback matched 0xA5");
        end

        @(posedge clk);
        cs   = 1'b0;
        we   = 1'b0;
        addr = 2'b00;

        #50;
        $display("===== ALL SPI MASTER TESTS PASSED =====");
        $finish;
    end

endmodule
