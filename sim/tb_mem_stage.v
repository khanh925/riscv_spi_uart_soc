`timescale 1ns/1ps

module tb_mem_stage;

  // =========================
  // Clock / Reset
  // =========================
  reg clk;
  reg rst_n;
  always #5 clk = ~clk;

  // =========================
  // Inputs to DUT
  // =========================
  reg  [31:0] pc_mem;
  reg  [31:0] alu_result_mem;
  reg  [31:0] rs2_val_mem;
  reg  [4:0]  rd_mem;
  reg         mem_to_reg_mem;
  reg         reg_write_mem;
  reg         mem_read_mem;
  reg         mem_write_mem;
  reg         branch_mem;
  reg         jump_mem;

  // SPI pins
  wire spi_sclk;
  wire spi_mosi;
  reg  spi_miso;
  wire spi_cs_n;

  // UART pins
  wire uart_tx;
  reg  uart_rx;

  // Outputs to MEM/WB
  wire [31:0] alu_result_mem_out;
  wire [31:0] dmem_rdata_mem_out;
  wire [4:0]  rd_mem_out;
  wire        mem_to_reg_mem_out;
  wire        reg_write_mem_out;

  // =========================
  // DUT
  // =========================
  mem_stage dut (
    .clk(clk),
    .rst_n(rst_n),

    .pc_mem(pc_mem),
    .alu_result_mem(alu_result_mem),
    .rs2_val_mem(rs2_val_mem),
    .rd_mem(rd_mem),
    .mem_to_reg_mem(mem_to_reg_mem),
    .reg_write_mem(reg_write_mem),
    .mem_read_mem(mem_read_mem),
    .mem_write_mem(mem_write_mem),
    .branch_mem(branch_mem),
    .jump_mem(jump_mem),

    .alu_result_mem_out(alu_result_mem_out),
    .dmem_rdata_mem_out(dmem_rdata_mem_out),
    .rd_mem_out(rd_mem_out),
    .mem_to_reg_mem_out(mem_to_reg_mem_out),
    .reg_write_mem_out(reg_write_mem_out),

    .spi_sclk(spi_sclk),
    .spi_mosi(spi_mosi),
    .spi_miso(spi_miso),
    .spi_cs_n(spi_cs_n),

    .uart_tx(uart_tx),
    .uart_rx(uart_rx)
  );

  // =========================
  // Helpers
  // =========================
  task expect32(input [31:0] got, input [31:0] exp, input [1023:0] msg);
    begin
      if (got !== exp) begin
        $display("FAIL: %s | got=0x%08h exp=0x%08h", msg, got, exp);
        $finish;
      end else begin
        $display("PASS: %s | 0x%08h", msg, got);
      end
    end
  endtask

  task expect1(input got, input exp, input [1023:0] msg);
    begin
      if (got !== exp) begin
        $display("FAIL: %s | got=%0d exp=%0d", msg, got, exp);
        $finish;
      end else begin
        $display("PASS: %s | %0d", msg, got);
      end
    end
  endtask

  // Drive one cycle access (combinational mux should settle quickly)
  task do_read_check(
    input [31:0] addr,
    input [31:0] spi_val,
    input [31:0] uart_val,
    input [31:0] dmem_val,
    input [31:0] expect_val,
    input [1023:0] name
  );
    begin
      alu_result_mem = addr;
      mem_read_mem   = 1'b1;
      mem_write_mem  = 1'b0;

      // force internal read buses so mux check is deterministic
      force dut.spi_rdata  = spi_val;
      force dut.uart_rdata = uart_val;
      force dut.dmem_rdata = dmem_val;

      #1; // allow combinational settle

      // Check decode wires (hierarchical)
      $display("---- %s ----", name);
      $display("addr=0x%08h | is_spi=%0d is_uart=%0d | spi_access=%0d uart_access=%0d dmem_access=%0d",
        addr, dut.is_spi, dut.is_uart, dut.spi_access, dut.uart_access, dut.dmem_access
      );

      expect32(dmem_rdata_mem_out, expect_val, {name, " : dmem_rdata_mem_out mux"});

      // release forces
      release dut.spi_rdata;
      release dut.uart_rdata;
      release dut.dmem_rdata;

      mem_read_mem = 1'b0;
      #1;
    end
  endtask

  task do_write_check(
    input [31:0] addr,
    input [1023:0] name,
    input exp_spi_access,
    input exp_uart_access,
    input exp_dmem_access
  );
    begin
      alu_result_mem = addr;
      mem_read_mem   = 1'b0;
      mem_write_mem  = 1'b1;

      #1;
      $display("---- %s ----", name);
      $display("addr=0x%08h | spi_access=%0d uart_access=%0d dmem_access=%0d | spi_we=%0d",
        addr, dut.spi_access, dut.uart_access, dut.dmem_access, dut.spi_we
      );

      expect1(dut.spi_access,  exp_spi_access,  {name, " : spi_access"});
      expect1(dut.uart_access, exp_uart_access, {name, " : uart_access"});
      expect1(dut.dmem_access, exp_dmem_access, {name, " : dmem_access"});

      // For SPI write, spi_we should be 1
      if (exp_spi_access) expect1(dut.spi_we, 1'b1, {name, " : spi_we asserted"});
      else               expect1(dut.spi_we, 1'b0, {name, " : spi_we deasserted"});

      mem_write_mem = 1'b0;
      #1;
    end
  endtask

  // =========================
  // Test sequence
  // =========================
  initial begin
    $display("===== MEM STAGE TEST START =====");
    $dumpfile("tb_mem_stage.vcd");
    $dumpvars(0, tb_mem_stage);
    clk = 0;
    rst_n = 0;

    pc_mem = 0;
    alu_result_mem = 0;
    rs2_val_mem = 0;
    rd_mem = 0;
    mem_to_reg_mem = 0;
    reg_write_mem = 0;
    mem_read_mem = 0;
    mem_write_mem = 0;
    branch_mem = 0;
    jump_mem = 0;

    spi_miso = 1'b0;
    uart_rx  = 1'b1; // idle high typical UART

    // reset pulse
    repeat (2) @(posedge clk);
    rst_n = 1;
    @(posedge clk);

    // =============================
    // TC0: Pass-through signals
    // =============================
    alu_result_mem  = 32'hDEAD_BEEF;
    rd_mem          = 5'd21;
    mem_to_reg_mem  = 1'b1;
    reg_write_mem   = 1'b1;
    #1;
    expect32(alu_result_mem_out, 32'hDEAD_BEEF, "TC0: alu_result pass-through");
    expect32({27'd0, rd_mem_out}, {27'd0, 5'd21}, "TC0: rd pass-through");
    expect1(mem_to_reg_mem_out, 1'b1, "TC0: mem_to_reg pass-through");
    expect1(reg_write_mem_out,  1'b1, "TC0: reg_write pass-through");

    // =============================
    // TC1: Read from SPI region -> expect spi_rdata
    // SPI_BASE 0x4000_0000
    // =============================
    do_read_check(
      32'h4000_000C,      // SPI RX_DATA
      32'hAAAA_0001,      // spi_rdata
      32'hBBBB_0002,      // uart_rdata
      32'hCCCC_0003,      // dmem_rdata
      32'hAAAA_0001,      // expected
      "TC1: SPI read mux selects spi_rdata"
    );

    // =============================
    // TC2: Read from UART region -> expect uart_rdata
    // UART_BASE 0x4000_1000
    // =============================
    do_read_check(
      32'h4000_1004,      // UART STATUS
      32'hAAAA_1111,
      32'hBBBB_2222,
      32'hCCCC_3333,
      32'hBBBB_2222,
      "TC2: UART read mux selects uart_rdata"
    );

    // =============================
    // TC3: Read from DMEM region -> expect dmem_rdata
    // =============================
    do_read_check(
      32'h0000_2000,
      32'hAAAA_7777,
      32'hBBBB_8888,
      32'hCCCC_9999,
      32'hCCCC_9999,
      "TC3: DMEM read mux selects dmem_rdata"
    );

    // =============================
    // TC4: Write decode - SPI write
    // =============================
    do_write_check(
      32'h4000_0008,      // SPI TX_DATA
      "TC4: SPI write decode",
      1'b1, 1'b0, 1'b0
    );

    // =============================
    // TC5: Write decode - UART write
    // =============================
    do_write_check(
      32'h4000_1008,      // UART TX_DATA
      "TC5: UART write decode",
      1'b0, 1'b1, 1'b0
    );

    // =============================
    // TC6: Write decode - DMEM write
    // =============================
    do_write_check(
      32'h0000_0100,
      "TC6: DMEM write decode",
      1'b0, 1'b0, 1'b1
    );

    $display("===== ALL MEM STAGE TESTS PASSED =====");
    $finish;
  end

endmodule
