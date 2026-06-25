// ex_mem_reg.v - Pipeline register between EX and MEM stages
// Latches ALU result, memory control signals, and write-back control signals.

`timescale 1ns/1ps

module ex_mem_reg (
    input  wire        clk,
    input  wire        rst_n,          // asynchronous active-low reset
    input  wire        stall,          // hold current values
    input  wire        flush,          // insert bubble

    // From EX stage
    input  wire [31:0] pc_in,
    input  wire [31:0] alu_result_in,
    input  wire [31:0] rs2_val_in,
    input  wire [4:0]  rd_in,
    input  wire        mem_to_reg_in,
    input  wire        reg_write_in,
    input  wire        mem_read_in,
    input  wire        mem_write_in,
    input  wire        branch_in,
    input  wire        jump_in,

    // To MEM stage
    output reg  [31:0] pc_out,
    output reg  [31:0] alu_result_out,
    output reg  [31:0] rs2_val_out,
    output reg  [4:0]  rd_out,
    output reg         mem_to_reg_out,
    output reg         reg_write_out,
    output reg         mem_read_out,
    output reg         mem_write_out,
    output reg         branch_out,
    output reg         jump_out
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_out         <= 32'h0000_0000;
            alu_result_out <= 32'h0000_0000;
            rs2_val_out    <= 32'h0000_0000;
            rd_out         <= 5'd0;
            mem_to_reg_out <= 1'b0;
            reg_write_out  <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            branch_out     <= 1'b0;
            jump_out       <= 1'b0;
        end else if (flush) begin
            pc_out         <= 32'h0000_0000;
            alu_result_out <= 32'h0000_0000;
            rs2_val_out    <= 32'h0000_0000;
            rd_out         <= 5'd0;
            mem_to_reg_out <= 1'b0;
            reg_write_out  <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            branch_out     <= 1'b0;
            jump_out       <= 1'b0;
        end else if (!stall) begin
            pc_out         <= pc_in;
            alu_result_out <= alu_result_in;
            rs2_val_out    <= rs2_val_in;
            rd_out         <= rd_in;
            mem_to_reg_out <= mem_to_reg_in;
            reg_write_out  <= reg_write_in;
            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;
            branch_out     <= branch_in;
            jump_out       <= jump_in;
        end
        // If stall = 1, keep current values
    end

endmodule
