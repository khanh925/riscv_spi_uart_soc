// id_stage.v - Instruction Decode stage
// Decodes instruction, generates control signals,
// reads registers, and produces immediate value.

`timescale 1ns/1ps

module id_stage (
    input  wire        clk,
    input  wire        rst_n,

    // From IF/ID pipeline register
    input  wire [31:0] pc_id,
    input  wire [31:0] instr_id,

    // From WB stage
    input  wire        wb_we,
    input  wire [4:0]  wb_rd,
    input  wire [31:0] wb_data,

    // To ID/EX pipeline register - data
    output wire [31:0] pc_id_out,
    output wire [31:0] rs1_val_id,
    output wire [31:0] rs2_val_id,
    output wire [31:0] imm_id,
    output wire [4:0]  rd_id,
    output wire [4:0]  rs1_addr_id,
    output wire [4:0]  rs2_addr_id,
    output wire [2:0]  funct3_id,
    output wire        funct7b5_id,

    // To ID/EX pipeline register - control
    output wire        alu_src_id,
    output wire        mem_to_reg_id,
    output wire        reg_write_id,
    output wire        mem_read_id,
    output wire        mem_write_id,
    output wire        branch_id,
    output wire        jump_id,
    output wire [1:0]  alu_op_id,
    output wire        is_auipc_id,

    // Optional debug outputs
    output wire [31:0] dbg_rs1,
    output wire [31:0] dbg_rs2,
    output wire [31:0] dbg_imm
);

    // -------------------------------------------------
    // Instruction field decoding
    // -------------------------------------------------
    wire [6:0] opcode;
    wire [4:0] rd;
    wire [2:0] funct3;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [6:0] funct7;

    assign opcode = instr_id[6:0];
    assign rd     = instr_id[11:7];
    assign funct3 = instr_id[14:12];
    assign rs1    = instr_id[19:15];
    assign rs2    = instr_id[24:20];
    assign funct7 = instr_id[31:25];

    // -------------------------------------------------
    // Main control unit
    // -------------------------------------------------
    control_unit u_ctrl (
        .opcode     (opcode),
        .alu_src    (alu_src_id),
        .mem_to_reg (mem_to_reg_id),
        .reg_write  (reg_write_id),
        .mem_read   (mem_read_id),
        .mem_write  (mem_write_id),
        .branch     (branch_id),
        .jump       (jump_id),
        .alu_op     (alu_op_id),
        .is_auipc   (is_auipc_id)
    );

    // -------------------------------------------------
    // Immediate generator
    // -------------------------------------------------
    imm_gen u_imm (
        .instr (instr_id),
        .imm   (imm_id)
    );

    // -------------------------------------------------
    // Register file with write-back feedback
    // -------------------------------------------------
    regfile u_rf (
        .clk   (clk),
        .rst_n (rst_n),
        .we    (wb_we),
        .wa    (wb_rd),
        .wd    (wb_data),
        .ra1   (rs1),
        .ra2   (rs2),
        .rd1   (rs1_val_id),
        .rd2   (rs2_val_id)
    );

    // -------------------------------------------------
    // Outputs to ID/EX pipeline register
    // -------------------------------------------------
    assign pc_id_out   = pc_id;
    assign rd_id       = rd;
    assign rs1_addr_id = rs1;
    assign rs2_addr_id = rs2;
    assign funct3_id   = funct3;
    assign funct7b5_id = funct7[5];

    // -------------------------------------------------
    // Debug outputs
    // -------------------------------------------------
    assign dbg_rs1 = rs1_val_id;
    assign dbg_rs2 = rs2_val_id;
    assign dbg_imm = imm_id;

endmodule
