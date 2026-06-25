// mem_wb_reg.v - MEM/WB pipeline register

`timescale 1ns/1ps

module mem_wb_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        stall,
    input  wire        flush,

    // From MEM stage
    input  wire [31:0] alu_result_in,
    input  wire [31:0] dmem_rdata_in,
    input  wire [4:0]  rd_in,
    input  wire        mem_to_reg_in,
    input  wire        reg_write_in,

    // To WB stage
    output reg  [31:0] alu_result_out,
    output reg  [31:0] dmem_rdata_out,
    output reg  [4:0]  rd_out,
    output reg         mem_to_reg_out,
    output reg         reg_write_out
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            alu_result_out <= 32'h0000_0000;
            dmem_rdata_out <= 32'h0000_0000;
            rd_out         <= 5'd0;
            mem_to_reg_out <= 1'b0;
            reg_write_out  <= 1'b0;
        end else if (flush) begin
            alu_result_out <= 32'h0000_0000;
            dmem_rdata_out <= 32'h0000_0000;
            rd_out         <= 5'd0;
            mem_to_reg_out <= 1'b0;
            reg_write_out  <= 1'b0;
        end else if (!stall) begin
            alu_result_out <= alu_result_in;
            dmem_rdata_out <= dmem_rdata_in;
            rd_out         <= rd_in;
            mem_to_reg_out <= mem_to_reg_in;
            reg_write_out  <= reg_write_in;
        end
        // If stall = 1, keep current values
    end

endmodule
