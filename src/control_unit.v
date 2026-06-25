// control_unit.v - Main control unit for RV32I

`timescale 1ns/1ps

module control_unit (
    input  wire [6:0] opcode,

    output reg        alu_src,
    output reg        mem_to_reg,
    output reg        reg_write,
    output reg        mem_read,
    output reg        mem_write,
    output reg        branch,
    output reg        jump,
    output reg  [1:0] alu_op,
    output reg        is_auipc
);

    always @(*) begin
        // Default values
        alu_src    = 1'b0;
        mem_to_reg = 1'b0;
        reg_write  = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        branch     = 1'b0;
        jump       = 1'b0;
        alu_op     = 2'b00;
        is_auipc   = 1'b0;

        case (opcode)

            // R-type: ADD, SUB, AND, OR, XOR, SLT, etc.
            7'b0110011: begin
                alu_src    = 1'b0;   // Use rs2
                mem_to_reg = 1'b0;   // Write ALU result
                reg_write  = 1'b1;
                alu_op     = 2'b10;  // Decode using funct3/funct7 in alu_control
            end

            // I-type ALU: ADDI, ANDI, ORI, etc.
            7'b0010011: begin
                alu_src    = 1'b1;   // Use immediate
                mem_to_reg = 1'b0;
                reg_write  = 1'b1;
                alu_op     = 2'b10;
            end

            // LOAD: LW
            7'b0000011: begin
                alu_src    = 1'b1;   // Base + offset
                mem_to_reg = 1'b1;   // Write data memory output
                reg_write  = 1'b1;
                mem_read   = 1'b1;
                alu_op     = 2'b00;  // ALU performs ADD
            end

            // STORE: SW
            7'b0100011: begin
                alu_src    = 1'b1;   // Base + offset
                mem_write  = 1'b1;
                alu_op     = 2'b00;  // ALU performs ADD
            end

            // BRANCH: BEQ, BNE, BLT, BGE, etc.
            7'b1100011: begin
                alu_src    = 1'b0;
                branch     = 1'b1;
                alu_op     = 2'b01;  // ALU performs SUB/comparison
            end

            // JAL
            7'b1101111: begin
                jump       = 1'b1;
                reg_write  = 1'b1;   // Write PC + 4 to rd
                alu_src    = 1'b1;
                alu_op     = 2'b00;
            end

            // JALR
            7'b1100111: begin
                jump       = 1'b1;
                reg_write  = 1'b1;   // Write PC + 4 to rd
                alu_src    = 1'b1;   // rs1 + immediate
                alu_op     = 2'b00;
            end

            // LUI
            7'b0110111: begin
                alu_src    = 1'b1;
                reg_write  = 1'b1;
                alu_op     = 2'b11;  // ALU COPYB
            end

            // AUIPC
            7'b0010111: begin
                alu_src    = 1'b1;
                reg_write  = 1'b1;
                alu_op     = 2'b00;  // PC + immediate
                is_auipc   = 1'b1;
            end

            default: begin
                // Keep default values
            end

        endcase
    end

endmodule
