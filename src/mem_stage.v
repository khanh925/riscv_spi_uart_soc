// mem_stage.v - Memory stage
// Handles data memory access and memory-mapped SPI/UART peripherals.

`timescale 1ns/1ps

module mem_stage (
    input  wire        clk,
    input  wire        rst_n,

    // From EX/MEM pipeline register
    input  wire [31:0] pc_mem,
    input  wire [31:0] alu_result_mem,
    input  wire [31:0] rs2_val_mem,
    input  wire [4:0]  rd_mem,
    input  wire        mem_to_reg_mem,
    input  wire        reg_write_mem,
    input  wire        mem_read_mem,
    input  wire        mem_write_mem,
    input  wire        branch_mem,
    input  wire        jump_mem,

    // To MEM/WB pipeline register
    output wire [31:0] alu_result_mem_out,
    output wire [31:0] dmem_rdata_mem_out,
    output wire [4:0]  rd_mem_out,
    output wire        mem_to_reg_mem_out,
    output wire        reg_write_mem_out,

    // SPI pins
    output wire        spi_sclk,
    output wire        spi_mosi,
    input  wire        spi_miso,
    output wire        spi_cs_n,

    // UART pins
    output wire        uart_tx,
    input  wire        uart_rx
);

    // -------------------------------------------------
    // Pass-through signals to MEM/WB pipeline register
    // -------------------------------------------------
    assign alu_result_mem_out = alu_result_mem;
    assign rd_mem_out         = rd_mem;
    assign mem_to_reg_mem_out = mem_to_reg_mem;
    assign reg_write_mem_out  = reg_write_mem;

    // -------------------------------------------------
    // Address decode
    // -------------------------------------------------
    localparam [31:0] SPI_BASE_ADDR  = 32'h4000_0000;
    localparam [31:0] UART_BASE_ADDR = 32'h4000_1000;

    wire is_spi;
    wire is_uart;

    assign is_spi  = (alu_result_mem[31:4] == SPI_BASE_ADDR[31:4]);
    assign is_uart = (alu_result_mem[31:4] == UART_BASE_ADDR[31:4]);

    wire spi_access;
    wire uart_access;
    wire dmem_access;

    assign spi_access  = (mem_read_mem | mem_write_mem) & is_spi;
    assign uart_access = (mem_read_mem | mem_write_mem) & is_uart;
    assign dmem_access = (mem_read_mem | mem_write_mem) & ~is_spi & ~is_uart;

    // -------------------------------------------------
    // SPI master memory-mapped peripheral
    // -------------------------------------------------
    wire        spi_cs;
    wire        spi_we;
    wire [1:0]  spi_addr;
    wire [31:0] spi_wdata;
    wire [31:0] spi_rdata;

    assign spi_cs    = spi_access;
    assign spi_we    = spi_access & mem_write_mem;
    assign spi_addr  = alu_result_mem[3:2];
    assign spi_wdata = rs2_val_mem;

    spi_master u_spi (
        .clk   (clk),
        .rst_n (rst_n),

        .cs    (spi_cs),
        .we    (spi_we),
        .addr  (spi_addr),
        .wdata (spi_wdata),
        .rdata (spi_rdata),

        .sclk  (spi_sclk),
        .mosi  (spi_mosi),
        .miso  (spi_miso),
        .cs_n  (spi_cs_n)
    );

    // -------------------------------------------------
    // UART memory-mapped peripheral
    // -------------------------------------------------
    wire [31:0] uart_rdata;
    wire [1:0]  uart_addr;
    wire [31:0] uart_wdata;

    assign uart_addr  = alu_result_mem[3:2];
    assign uart_wdata = rs2_val_mem;

    uart_mm #(
        .CLKS_PER_BIT(434)
    ) u_uart_mm (
        .clk   (clk),
        .rst_n (rst_n),

        .cs    (uart_access),
        .we    (uart_access & mem_write_mem),
        .addr  (uart_addr),
        .wdata (uart_wdata),
        .rdata (uart_rdata),

        .tx    (uart_tx),
        .rx    (uart_rx)
    );

    // -------------------------------------------------
    // Regular data memory
    // -------------------------------------------------
    wire [31:0] dmem_rdata;

    dmem u_dmem (
        .clk       (clk),
        .rst_n     (rst_n),
        .mem_read  (dmem_access & mem_read_mem),
        .mem_write (dmem_access & mem_write_mem),
        .addr      (alu_result_mem),
        .wdata     (rs2_val_mem),
        .rdata     (dmem_rdata)
    );

    // -------------------------------------------------
    // Read-data mux back to pipeline
    // -------------------------------------------------
    assign dmem_rdata_mem_out =
        (spi_access  & mem_read_mem) ? spi_rdata  :
        (uart_access & mem_read_mem) ? uart_rdata :
                                       dmem_rdata;

endmodule
