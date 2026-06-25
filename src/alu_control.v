// alu_control.v - Decodes ALU operation for RISC-V RV32I
// Inputs come from ID/EX pipeline stage
// Outputs a 5-bit control code for ALU

`timescale 1ns/1ps

module alu_control (
    input  wire [1:0] alu_op,       // from main control unit
    input  wire [2:0] funct3,       // instruction funct3
    input  wire       funct7_bit5,  // funct7[5]: 0 = ADD/SRL, 1 = SUB/SRA
    output reg  [4:0] alu_ctrl      // output ALU opcode
);

    // Must match ALU localparams in alu.v
    localparam ALU_ADD   = 5'd0;
    localparam ALU_SUB   = 5'd1;
    localparam ALU_AND   = 5'd2;
    localparam ALU_OR    = 5'd3;
    localparam ALU_XOR   = 5'd4;
    localparam ALU_SLT   = 5'd5;
    localparam ALU_SLTU  = 5'd6;
    localparam ALU_SLL   = 5'd7;
    localparam ALU_SRL   = 5'd8;
    localparam ALU_SRA   = 5'd9;
    localparam ALU_COPYB = 5'd10;

    always @(*) begin
        case (alu_op)

            // 00 = I-type immediate / load / store address calculation
            2'b00: begin
                alu_ctrl = ALU_ADD;
            end

            // 01 = branch instructions
            2'b01: begin
                alu_ctrl = ALU_SUB;
            end

            // 10 = R-type instructions
            2'b10: begin
                case (funct3)
                    3'b000:  alu_ctrl = (funct7_bit5) ? ALU_SUB : ALU_ADD;  // ADD/SUB
                    3'b111:  alu_ctrl = ALU_AND;
                    3'b110:  alu_ctrl = ALU_OR;
                    3'b100:  alu_ctrl = ALU_XOR;
                    3'b010:  alu_ctrl = ALU_SLT;
                    3'b011:  alu_ctrl = ALU_SLTU;
                    3'b001:  alu_ctrl = ALU_SLL;
                    3'b101:  alu_ctrl = (funct7_bit5) ? ALU_SRA : ALU_SRL;  // SRA/SRL
                    default: alu_ctrl = ALU_ADD;
                endcase
            end

            // 11 = pass immediate / operand B
            2'b11: begin
                alu_ctrl = ALU_COPYB;
            end

            default: begin
                alu_ctrl = ALU_ADD;
            end

        endcase
    end

endmodule
