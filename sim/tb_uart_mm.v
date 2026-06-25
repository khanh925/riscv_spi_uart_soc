`timescale 1ns/1ps

module tb_uart_mm;

    // -----------------------------
    // Clock / Reset
    // -----------------------------
    reg clk;
    reg rst_n;

    initial clk = 1'b0;
    always #5 clk = ~clk; // 100 MHz simulation clock

    // -----------------------------
    // MMIO bus
    // -----------------------------
    reg        cs;
    reg        we;
    reg [1:0]  addr;
    reg [31:0] wdata;
    wire [31:0] rdata;

    // -----------------------------
    // UART pins: loopback TX -> RX
    // -----------------------------
    wire tx;
    wire rx;

    assign rx = tx;

    // -----------------------------
    // DUT
    // -----------------------------
    localparam integer CLKS_PER_BIT = 4;

    uart_mm #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) dut (
        .clk   (clk),
        .rst_n (rst_n),

        .cs    (cs),
        .we    (we),
        .addr  (addr),
        .wdata (wdata),
        .rdata (rdata),

        .tx    (tx),
        .rx    (rx)
    );

    // -----------------------------
    // Register addresses
    // -----------------------------
    localparam [1:0] ADDR_CTRL   = 2'b00;
    localparam [1:0] ADDR_STATUS = 2'b01;
    localparam [1:0] ADDR_TXDATA = 2'b10;
    localparam [1:0] ADDR_RXDATA = 2'b11;

    integer errors;

    // -----------------------------
    // MMIO write task
    // -----------------------------
    task mmio_write;
        input [1:0]  a;
        input [31:0] d;
        begin
            @(negedge clk);
            cs    = 1'b1;
            we    = 1'b1;
            addr  = a;
            wdata = d;

            @(negedge clk);
            cs    = 1'b0;
            we    = 1'b0;
            addr  = 2'b00;
            wdata = 32'h0000_0000;
        end
    endtask

    // -----------------------------
    // MMIO read task
    // -----------------------------
    task mmio_read;
        input  [1:0]  a;
        output [31:0] d;
        begin
            @(negedge clk);
            cs    = 1'b1;
            we    = 1'b0;
            addr  = a;

            @(negedge clk);
            d = rdata;

            cs   = 1'b0;
            addr = 2'b00;
        end
    endtask

    // -----------------------------
    // Wait until RX_VALID = 1
    // -----------------------------
    task wait_rx_valid;
        integer timeout;
        reg [31:0] st;
        reg done_wait;
        begin
            timeout   = 0;
            st        = 32'h0000_0000;
            done_wait = 1'b0;

            while (!done_wait && timeout <= 2000) begin
                mmio_read(ADDR_STATUS, st);

                if (st[1] == 1'b1) begin
                    done_wait = 1'b1;
                end else begin
                    timeout = timeout + 1;
                end
            end

            if (!done_wait) begin
                $display("FAIL: timeout waiting RX_VALID. STATUS=0x%08h", st);
                errors = errors + 1;
            end else begin
                $display("PASS: RX_VALID asserted. STATUS=0x%08h", st);
            end
        end
    endtask

    // -----------------------------
    // Main test
    // -----------------------------
    reg [31:0] st;
    reg [31:0] rd;
    reg [7:0]  tx_byte;

    initial begin
        $display("==============================================");
        $display("UART_MM TEST START");
        $display("==============================================");

        $dumpfile("tb_uart_mm.vcd");
        $dumpvars(0, tb_uart_mm);

        errors = 0;

        cs    = 1'b0;
        we    = 1'b0;
        addr  = 2'b00;
        wdata = 32'h0000_0000;

        rst_n = 1'b0;

        // Reset
        repeat (5) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        $display("UART_MM loopback TX->RX, CLKS_PER_BIT=%0d", CLKS_PER_BIT);

        // Clear RX_VALID flag first
        mmio_write(ADDR_CTRL, 32'h0000_0002);

        // -------------------------------------------------
        // 1) Send one byte
        // -------------------------------------------------
        tx_byte = 8'h4C; // ASCII 'L'

        mmio_write(ADDR_TXDATA, {24'h000000, tx_byte});
        mmio_write(ADDR_CTRL,   32'h0000_0001); // TX_START

        // -------------------------------------------------
        // 2) Wait until RX_VALID is set
        // -------------------------------------------------
        wait_rx_valid();

        // -------------------------------------------------
        // 3) Read RX_DATA and compare
        // -------------------------------------------------
        mmio_read(ADDR_RXDATA, rd);

        if (rd[7:0] !== tx_byte) begin
            $display("FAIL: RX_DATA mismatch. expected=0x%02h got=0x%02h", tx_byte, rd[7:0]);
            errors = errors + 1;
        end else begin
            $display("PASS: RX_DATA matched = 0x%02h", rd[7:0]);
        end

        // -------------------------------------------------
        // 4) Confirm RX_VALID is sticky
        // -------------------------------------------------
        mmio_read(ADDR_STATUS, st);

        if (st[1] !== 1'b1) begin
            $display("FAIL: RX_VALID not set in STATUS. STATUS=0x%08h", st);
            errors = errors + 1;
        end else begin
            $display("PASS: RX_VALID sticky flag is set. STATUS=0x%08h", st);
        end

        // -------------------------------------------------
        // 5) Clear RX_VALID
        // -------------------------------------------------
        mmio_write(ADDR_CTRL, 32'h0000_0002);

        mmio_read(ADDR_STATUS, st);

        if (st[1] !== 1'b0) begin
            $display("FAIL: RX_VALID did not clear. STATUS=0x%08h", st);
            errors = errors + 1;
        end else begin
            $display("PASS: RX_VALID cleared. STATUS=0x%08h", st);
        end

        // -------------------------------------------------
        // Summary
        // -------------------------------------------------
        $display("==============================================");
        $display("UART_MM test finished, errors = %0d", errors);

        if (errors == 0) begin
            $display("ALL UART_MM TESTS PASSED");
        end else begin
            $display("UART_MM TEST FAILED");
        end

        $display("==============================================");

        $finish;
    end

endmodule
