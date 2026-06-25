// dummy_top.v - Top-level 5-stage pipelined RISC-V SoC with SPI and UART

`timescale 1ns/1ps

module dummy_top (
    input  wire        clk,
    input  wire        rst_n,

    output wire [31:0] dbg_pc,

    // SPI pins
    output wire        spi_sclk,
    output wire        spi_mosi,
    input  wire        spi_miso,
    output wire        spi_cs_n,

    // UART pins
    output wire        uart_tx,
    input  wire        uart_rx
);

    // ========================================================
    // IF stage
    // ========================================================
    wire [31:0] pc_if;
    wire [31:0] instr_if;
    wire [31:0] pc_next;

    // ========================================================
    // Hazard / flush control
    // ========================================================
    wire stall_if;
    wire stall_id;
    wire flush_ex_data;
    wire branch_taken_ex;

    wire flush_ifid;
    wire flush_idex;

    assign flush_ifid = branch_taken_ex;
    assign flush_idex = flush_ex_data | branch_taken_ex;

    if_stage u_if (
        .clk      (clk),
        .rst_n    (rst_n),
        .stall_if (stall_if),
        .pc_next  (pc_next),
        .pc_curr  (pc_if),
        .instr_if (instr_if)
    );

    assign dbg_pc = pc_if;

    // ========================================================
    // IF/ID pipeline register
    // ========================================================
    wire [31:0] pc_id;
    wire [31:0] instr_id;

    if_id_reg u_if_id (
        .clk       (clk),
        .rst_n     (rst_n),
        .stall     (stall_if),
        .flush     (flush_ifid),
        .pc_in     (pc_if),
        .instr_in  (instr_if),
        .pc_out    (pc_id),
        .instr_out (instr_id)
    );

    // ========================================================
    // ID stage
    // ========================================================
    wire [31:0] pc_id_out;
    wire [31:0] rs1_val_id;
    wire [31:0] rs2_val_id;
    wire [31:0] imm_id;

    wire [4:0] rd_id;
    wire [4:0] rs1_addr_id;
    wire [4:0] rs2_addr_id;

    wire [2:0] funct3_id;
    wire       funct7b5_id;

    wire       alu_src_id;
    wire       mem_to_reg_id;
    wire       reg_write_id;
    wire       mem_read_id;
    wire       mem_write_id;
    wire       branch_id;
    wire       jump_id;
    wire [1:0] alu_op_id;
    wire       is_auipc_id;

    // Write-back feedback
    wire        wb_we;
    wire [4:0]  wb_rd;
    wire [31:0] wb_data;

    id_stage u_id (
        .clk           (clk),
        .rst_n         (rst_n),

        .pc_id         (pc_id),
        .instr_id      (instr_id),

        .wb_we         (wb_we),
        .wb_rd         (wb_rd),
        .wb_data       (wb_data),

        .pc_id_out     (pc_id_out),
        .rs1_val_id    (rs1_val_id),
        .rs2_val_id    (rs2_val_id),
        .imm_id        (imm_id),
        .rd_id         (rd_id),
        .rs1_addr_id   (rs1_addr_id),
        .rs2_addr_id   (rs2_addr_id),
        .funct3_id     (funct3_id),
        .funct7b5_id   (funct7b5_id),

        .alu_src_id    (alu_src_id),
        .mem_to_reg_id (mem_to_reg_id),
        .reg_write_id  (reg_write_id),
        .mem_read_id   (mem_read_id),
        .mem_write_id  (mem_write_id),
        .branch_id     (branch_id),
        .jump_id       (jump_id),
        .alu_op_id     (alu_op_id),
        .is_auipc_id   (is_auipc_id),

        .dbg_rs1       (),
        .dbg_rs2       (),
        .dbg_imm       ()
    );

    // ========================================================
    // ID/EX pipeline register
    // ========================================================
    wire [31:0] pc_ex;
    wire [31:0] rs1_val_ex;
    wire [31:0] rs2_val_ex;
    wire [31:0] imm_ex;

    wire [4:0] rd_ex;
    wire [4:0] rs1_addr_ex;
    wire [4:0] rs2_addr_ex;

    wire [2:0] funct3_ex;
    wire       funct7b5_ex;

    wire       alu_src_ex;
    wire       mem_to_reg_ex;
    wire       reg_write_ex;
    wire       mem_read_ex;
    wire       mem_write_ex;
    wire       branch_ex;
    wire       jump_ex;
    wire [1:0] alu_op_ex;
    wire       is_auipc_ex;

    id_ex_reg u_id_ex (
        .clk            (clk),
        .rst_n          (rst_n),
        .stall          (stall_id),
        .flush          (flush_idex),

        .pc_in          (pc_id_out),
        .rs1_in         (rs1_val_id),
        .rs2_in         (rs2_val_id),
        .imm_in         (imm_id),
        .rd_in          (rd_id),
        .rs1_addr_in    (rs1_addr_id),
        .rs2_addr_in    (rs2_addr_id),
        .funct3_in      (funct3_id),
        .funct7b5_in    (funct7b5_id),
        .alu_src_in     (alu_src_id),
        .mem_to_reg_in  (mem_to_reg_id),
        .reg_write_in   (reg_write_id),
        .mem_read_in    (mem_read_id),
        .mem_write_in   (mem_write_id),
        .branch_in      (branch_id),
        .jump_in        (jump_id),
        .is_auipc_in    (is_auipc_id),
        .alu_op_in      (alu_op_id),

        .pc_out         (pc_ex),
        .rs1_out        (rs1_val_ex),
        .rs2_out        (rs2_val_ex),
        .imm_out        (imm_ex),
        .rd_out         (rd_ex),
        .rs1_addr_out   (rs1_addr_ex),
        .rs2_addr_out   (rs2_addr_ex),
        .funct3_out     (funct3_ex),
        .funct7b5_out   (funct7b5_ex),
        .alu_src_out    (alu_src_ex),
        .mem_to_reg_out (mem_to_reg_ex),
        .reg_write_out  (reg_write_ex),
        .mem_read_out   (mem_read_ex),
        .mem_write_out  (mem_write_ex),
        .branch_out     (branch_ex),
        .jump_out       (jump_ex),
        .is_auipc_out   (is_auipc_ex),
        .alu_op_out     (alu_op_ex)
    );

    // ========================================================
    // Hazard detection unit
    // ========================================================
    hazard_unit u_hazard (
        .ex_mem_read (mem_read_ex),
        .ex_rd       (rd_ex),
        .id_rs1      (rs1_addr_id),
        .id_rs2      (rs2_addr_id),

        .stall_if    (stall_if),
        .stall_id    (stall_id),
        .flush_ex    (flush_ex_data)
    );

    // ========================================================
    // EX stage
    // ========================================================
    wire [31:0] pc_ex_to_mem;
    wire [31:0] alu_result_ex;
    wire [31:0] rs2_val_ex_to_mem;
    wire [4:0]  rd_ex_to_mem;

    wire        mem_to_reg_ex_to_mem;
    wire        reg_write_ex_to_mem;
    wire        mem_read_ex_to_mem;
    wire        mem_write_ex_to_mem;
    wire        branch_ex_to_mem;
    wire        jump_ex_to_mem;

    wire [31:0] pc_mem;
    wire [31:0] alu_result_mem;
    wire [31:0] rs2_val_mem;
    wire [4:0]  rd_mem;

    wire        mem_to_reg_mem;
    wire        reg_write_mem;
    wire        mem_read_mem;
    wire        mem_write_mem;
    wire        branch_mem;
    wire        jump_mem;

    ex_stage u_ex (
        .pc_ex             (pc_ex),
        .rs1_val_ex        (rs1_val_ex),
        .rs2_val_ex        (rs2_val_ex),
        .imm_ex            (imm_ex),
        .rd_ex             (rd_ex),
        .rs1_addr_ex       (rs1_addr_ex),
        .rs2_addr_ex       (rs2_addr_ex),
        .funct3_ex         (funct3_ex),
        .funct7b5_ex       (funct7b5_ex),
        .alu_src_ex        (alu_src_ex),
        .mem_to_reg_ex     (mem_to_reg_ex),
        .reg_write_ex      (reg_write_ex),
        .mem_read_ex       (mem_read_ex),
        .mem_write_ex      (mem_write_ex),
        .branch_ex         (branch_ex),
        .jump_ex           (jump_ex),
        .is_auipc_ex       (is_auipc_ex),
        .alu_op_ex         (alu_op_ex),

        .exmem_alu_result  (alu_result_mem),
        .exmem_rd          (rd_mem),
        .exmem_reg_write   (reg_write_mem),

        .wb_data           (wb_data),
        .wb_rd             (wb_rd),
        .wb_we             (wb_we),

        .pc_ex_out         (pc_ex_to_mem),
        .alu_result_ex     (alu_result_ex),
        .rs2_val_ex_out    (rs2_val_ex_to_mem),
        .rd_ex_out         (rd_ex_to_mem),
        .mem_to_reg_ex_out (mem_to_reg_ex_to_mem),
        .reg_write_ex_out  (reg_write_ex_to_mem),
        .mem_read_ex_out   (mem_read_ex_to_mem),
        .mem_write_ex_out  (mem_write_ex_to_mem),
        .branch_ex_out     (branch_ex_to_mem),
        .jump_ex_out       (jump_ex_to_mem),

        .branch_taken_ex   (branch_taken_ex),
        .pc_next           (pc_next)
    );

    // ========================================================
    // EX/MEM pipeline register
    // ========================================================
    ex_mem_reg u_ex_mem (
        .clk            (clk),
        .rst_n          (rst_n),
        .stall          (1'b0),
        .flush          (1'b0),

        .pc_in          (pc_ex_to_mem),
        .alu_result_in  (alu_result_ex),
        .rs2_val_in     (rs2_val_ex_to_mem),
        .rd_in          (rd_ex_to_mem),
        .mem_to_reg_in  (mem_to_reg_ex_to_mem),
        .reg_write_in   (reg_write_ex_to_mem),
        .mem_read_in    (mem_read_ex_to_mem),
        .mem_write_in   (mem_write_ex_to_mem),
        .branch_in      (branch_ex_to_mem),
        .jump_in        (jump_ex_to_mem),

        .pc_out         (pc_mem),
        .alu_result_out (alu_result_mem),
        .rs2_val_out    (rs2_val_mem),
        .rd_out         (rd_mem),
        .mem_to_reg_out (mem_to_reg_mem),
        .reg_write_out  (reg_write_mem),
        .mem_read_out   (mem_read_mem),
        .mem_write_out  (mem_write_mem),
        .branch_out     (branch_mem),
        .jump_out       (jump_mem)
    );

    // ========================================================
    // MEM stage
    // ========================================================
    wire [31:0] alu_result_mem_to_wb;
    wire [31:0] dmem_rdata_mem_to_wb;
    wire [4:0]  rd_mem_to_wb;
    wire        mem_to_reg_mem_to_wb;
    wire        reg_write_mem_to_wb;

    mem_stage u_mem (
        .clk                 (clk),
        .rst_n               (rst_n),

        .pc_mem              (pc_mem),
        .alu_result_mem      (alu_result_mem),
        .rs2_val_mem         (rs2_val_mem),
        .rd_mem              (rd_mem),
        .mem_to_reg_mem      (mem_to_reg_mem),
        .reg_write_mem       (reg_write_mem),
        .mem_read_mem        (mem_read_mem),
        .mem_write_mem       (mem_write_mem),
        .branch_mem          (branch_mem),
        .jump_mem            (jump_mem),

        .alu_result_mem_out  (alu_result_mem_to_wb),
        .dmem_rdata_mem_out  (dmem_rdata_mem_to_wb),
        .rd_mem_out          (rd_mem_to_wb),
        .mem_to_reg_mem_out  (mem_to_reg_mem_to_wb),
        .reg_write_mem_out   (reg_write_mem_to_wb),

        .spi_sclk            (spi_sclk),
        .spi_mosi            (spi_mosi),
        .spi_miso            (spi_miso),
        .spi_cs_n            (spi_cs_n),

        .uart_tx             (uart_tx),
        .uart_rx             (uart_rx)
    );

    // ========================================================
    // MEM/WB pipeline register
    // ========================================================
    wire [31:0] alu_result_wb;
    wire [31:0] dmem_rdata_wb;
    wire [4:0]  rd_wb;
    wire        mem_to_reg_wb;
    wire        reg_write_wb_int;

    mem_wb_reg u_mem_wb (
        .clk             (clk),
        .rst_n           (rst_n),
        .stall           (1'b0),
        .flush           (1'b0),

        .alu_result_in   (alu_result_mem_to_wb),
        .dmem_rdata_in   (dmem_rdata_mem_to_wb),
        .rd_in           (rd_mem_to_wb),
        .mem_to_reg_in   (mem_to_reg_mem_to_wb),
        .reg_write_in    (reg_write_mem_to_wb),

        .alu_result_out  (alu_result_wb),
        .dmem_rdata_out  (dmem_rdata_wb),
        .rd_out          (rd_wb),
        .mem_to_reg_out  (mem_to_reg_wb),
        .reg_write_out   (reg_write_wb_int)
    );

    // ========================================================
    // WB stage
    // ========================================================
    wb_stage u_wb (
        .alu_result_wb   (alu_result_wb),
        .dmem_rdata_wb   (dmem_rdata_wb),
        .rd_wb_in        (rd_wb),
        .mem_to_reg_wb   (mem_to_reg_wb),
        .reg_write_wb_in (reg_write_wb_int),

        .wb_we           (wb_we),
        .wb_rd           (wb_rd),
        .wb_data         (wb_data)
    );

endmodule
