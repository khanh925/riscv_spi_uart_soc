// ex_stage.v - Execute stage
// Performs ALU operation, forwarding, and branch decision.

`timescale 1ns/1ps

module ex_stage (
    // Inputs from ID/EX pipeline register
    input  wire [31:0] pc_ex,
    input  wire [31:0] rs1_val_ex,
    input  wire [31:0] rs2_val_ex,
    input  wire [31:0] imm_ex,
    input  wire [4:0]  rd_ex,
    input  wire [4:0]  rs1_addr_ex,
    input  wire [4:0]  rs2_addr_ex,
    input  wire [2:0]  funct3_ex,
    input  wire        funct7b5_ex,
    input  wire        alu_src_ex,
    input  wire        mem_to_reg_ex,
    input  wire        reg_write_ex,
    input  wire        mem_read_ex,
    input  wire        mem_write_ex,
    input  wire        branch_ex,
    input  wire        jump_ex,
    input  wire        is_auipc_ex,
    input  wire [1:0]  alu_op_ex,

    // Forwarding inputs from EX/MEM stage
    input  wire [31:0] exmem_alu_result,
    input  wire [4:0]  exmem_rd,
    input  wire        exmem_reg_write,

    // Forwarding inputs from WB stage
    input  wire [31:0] wb_data,
    input  wire [4:0]  wb_rd,
    input  wire        wb_we,

    // Outputs to EX/MEM pipeline register
    output wire [31:0] pc_ex_out,
    output wire [31:0] alu_result_ex,
    output wire [31:0] rs2_val_ex_out,
    output wire [4:0]  rd_ex_out,
    output wire        mem_to_reg_ex_out,
    output wire        reg_write_ex_out,
    output wire        mem_read_ex_out,
    output wire        mem_write_ex_out,
    output wire        branch_ex_out,
    output wire        jump_ex_out,

    // Control hazard information
    output wire        branch_taken_ex,
    output wire [31:0] pc_next
);

    // -------------------------------------------------
    // Forwarding Unit
    // -------------------------------------------------
    wire [1:0] forward_a;
    wire [1:0] forward_b;

    forwarding_unit u_fwd (
        .id_ex_rs1        (rs1_addr_ex),
        .id_ex_rs2        (rs2_addr_ex),
        .ex_mem_rd        (exmem_rd),
        .ex_mem_reg_write (exmem_reg_write),
        .mem_wb_rd        (wb_rd),
        .mem_wb_reg_write (wb_we),
        .forward_a        (forward_a),
        .forward_b        (forward_b)
    );

    // -------------------------------------------------
    // Forwarding operand selection
    // -------------------------------------------------
    reg [31:0] rs1_fwd;
    reg [31:0] rs2_fwd;

    always @(*) begin
        case (forward_a)
            2'b00:   rs1_fwd = rs1_val_ex;
            2'b10:   rs1_fwd = exmem_alu_result;
            2'b01:   rs1_fwd = wb_data;
            default: rs1_fwd = rs1_val_ex;
        endcase

        case (forward_b)
            2'b00:   rs2_fwd = rs2_val_ex;
            2'b10:   rs2_fwd = exmem_alu_result;
            2'b01:   rs2_fwd = wb_data;
            default: rs2_fwd = rs2_val_ex;
        endcase
    end

    // -------------------------------------------------
    // ALU operand selection
    // For AUIPC, operand A is PC.
    // Otherwise, operand A is rs1 after forwarding.
    // -------------------------------------------------
    wire [31:0] src_a;
    wire [31:0] src_b;

    assign src_a = is_auipc_ex ? pc_ex : rs1_fwd;
    assign src_b = alu_src_ex ? imm_ex : rs2_fwd;

    // -------------------------------------------------
    // ALU Control
    // -------------------------------------------------
    wire [4:0] alu_ctrl;

    alu_control u_alu_ctrl (
        .alu_op      (alu_op_ex),
        .funct3      (funct3_ex),
        .funct7_bit5 (funct7b5_ex),
        .alu_ctrl    (alu_ctrl)
    );

    // -------------------------------------------------
    // ALU
    // -------------------------------------------------
    wire        zero;
    wire        lt;
    wire        ltu;
    wire [31:0] alu_result;

    alu u_alu (
        .a      (src_a),
        .b      (src_b),
        .alu_op (alu_ctrl),
        .y      (alu_result),
        .zero   (zero),
        .lt     (lt),
        .ltu    (ltu)
    );

    // -------------------------------------------------
    // Branch / Jump decision
    // -------------------------------------------------
    wire [31:0] pc_target_ex;

    branch_unit u_branch (
        .branch_ex       (branch_ex),
        .jump_ex         (jump_ex),
        .funct3_ex       (funct3_ex),
        .pc_ex           (pc_ex),
        .rs1_val_ex      (rs1_fwd),
        .imm_ex          (imm_ex),
        .zero            (zero),
        .lt              (lt),
        .ltu             (ltu),
        .branch_taken_ex (branch_taken_ex),
        .pc_target_ex    (pc_target_ex)
    );

    assign pc_next = pc_target_ex;

    // -------------------------------------------------
    // Outputs to EX/MEM pipeline register
    // -------------------------------------------------
    assign pc_ex_out         = pc_ex;
    assign alu_result_ex     = alu_result;
    assign rs2_val_ex_out    = rs2_fwd;
    assign rd_ex_out         = rd_ex;

    assign mem_to_reg_ex_out = mem_to_reg_ex;
    assign reg_write_ex_out  = reg_write_ex;
    assign mem_read_ex_out   = mem_read_ex;
    assign mem_write_ex_out  = mem_write_ex;
    assign branch_ex_out     = branch_ex;
    assign jump_ex_out       = jump_ex;

endmodule
