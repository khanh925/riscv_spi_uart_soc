// id_ex_reg.v - ID/EX pipeline register

`timescale 1ns/1ps

module id_ex_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        stall,          // hold current contents
    input  wire        flush,          // insert bubble

    // From ID stage
    input  wire [31:0] pc_in,
    input  wire [31:0] rs1_in,
    input  wire [31:0] rs2_in,
    input  wire [31:0] imm_in,
    input  wire [4:0]  rd_in,
    input  wire [4:0]  rs1_addr_in,
    input  wire [4:0]  rs2_addr_in,
    input  wire [2:0]  funct3_in,
    input  wire        funct7b5_in,
    input  wire        alu_src_in,
    input  wire        mem_to_reg_in,
    input  wire        reg_write_in,
    input  wire        mem_read_in,
    input  wire        mem_write_in,
    input  wire        branch_in,
    input  wire        jump_in,
    input  wire        is_auipc_in,
    input  wire [1:0]  alu_op_in,

    // To EX stage
    output reg  [31:0] pc_out,
    output reg  [31:0] rs1_out,
    output reg  [31:0] rs2_out,
    output reg  [31:0] imm_out,
    output reg  [4:0]  rd_out,
    output reg  [4:0]  rs1_addr_out,
    output reg  [4:0]  rs2_addr_out,
    output reg  [2:0]  funct3_out,
    output reg         funct7b5_out,
    output reg         alu_src_out,
    output reg         mem_to_reg_out,
    output reg         reg_write_out,
    output reg         mem_read_out,
    output reg         mem_write_out,
    output reg         branch_out,
    output reg         jump_out,
    output reg         is_auipc_out,
    output reg  [1:0]  alu_op_out
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_out         <= 32'h0000_0000;
            rs1_out        <= 32'h0000_0000;
            rs2_out        <= 32'h0000_0000;
            imm_out        <= 32'h0000_0000;
            rd_out         <= 5'd0;
            rs1_addr_out   <= 5'd0;
            rs2_addr_out   <= 5'd0;
            funct3_out     <= 3'd0;
            funct7b5_out   <= 1'b0;
            alu_src_out    <= 1'b0;
            mem_to_reg_out <= 1'b0;
            reg_write_out  <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            branch_out     <= 1'b0;
            jump_out       <= 1'b0;
            is_auipc_out   <= 1'b0;
            alu_op_out     <= 2'b00;
        end else if (flush) begin
            pc_out         <= 32'h0000_0000;
            rs1_out        <= 32'h0000_0000;
            rs2_out        <= 32'h0000_0000;
            imm_out        <= 32'h0000_0000;
            rd_out         <= 5'd0;
            rs1_addr_out   <= 5'd0;
            rs2_addr_out   <= 5'd0;
            funct3_out     <= 3'd0;
            funct7b5_out   <= 1'b0;
            alu_src_out    <= 1'b0;
            mem_to_reg_out <= 1'b0;
            reg_write_out  <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            branch_out     <= 1'b0;
            jump_out       <= 1'b0;
            is_auipc_out   <= 1'b0;
            alu_op_out     <= 2'b00;
        end else if (!stall) begin
            pc_out         <= pc_in;
            rs1_out        <= rs1_in;
            rs2_out        <= rs2_in;
            imm_out        <= imm_in;
            rd_out         <= rd_in;
            rs1_addr_out   <= rs1_addr_in;
            rs2_addr_out   <= rs2_addr_in;
            funct3_out     <= funct3_in;
            funct7b5_out   <= funct7b5_in;
            alu_src_out    <= alu_src_in;
            mem_to_reg_out <= mem_to_reg_in;
            reg_write_out  <= reg_write_in;
            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;
            branch_out     <= branch_in;
            jump_out       <= jump_in;
            is_auipc_out   <= is_auipc_in;
            alu_op_out     <= alu_op_in;
        end
        // If stall = 1, keep current values
    end

endmodule
