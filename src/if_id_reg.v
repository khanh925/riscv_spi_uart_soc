// if_id_reg.v - IF/ID pipeline register

`timescale 1ns/1ps

module if_id_reg (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        stall,      // hold current value when stall = 1
    input  wire        flush,      // insert NOP into ID stage

    input  wire [31:0] pc_in,
    input  wire [31:0] instr_in,

    output reg  [31:0] pc_out,
    output reg  [31:0] instr_out
);

    // RISC-V NOP = ADDI x0, x0, 0 = 0x00000013
    localparam [31:0] NOP_INSTR = 32'h0000_0013;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_out    <= 32'h0000_0000;
            instr_out <= NOP_INSTR;
        end else if (flush) begin
            pc_out    <= 32'h0000_0000;
            instr_out <= NOP_INSTR;
        end else if (!stall) begin
            pc_out    <= pc_in;
            instr_out <= instr_in;
        end
        // If stall = 1, keep current values
    end

endmodule
