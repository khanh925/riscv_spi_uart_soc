// alu.v - RISC-V RV32I ALU
// Performs arithmetic and logic operations based on alu_ctrl code.
// alu_ctrl is generated from ALU Control Unit (alu_control.v).

`timescale 1ns/1ps

module alu (
    input  wire [31:0] a,        // Source A
    input  wire [31:0] b,        // Source B
    input  wire [4:0]  alu_op,   // ALU control code
    output reg  [31:0] y,        // ALU result
    output wire        zero,     // a == b
    output wire        lt,       // signed a < b
    output wire        ltu       // unsigned a < b
);

    // -------------------------------------------------
    // ALU operation decode
    // alu_op mapping must match alu_control.v
    // -------------------------------------------------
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

    // -------------------------------------------------
    // Comparison signals used for branch decisions
    // -------------------------------------------------
    assign zero = (a == b);
    assign lt   = ($signed(a) < $signed(b));
    assign ltu  = (a < b);

    // -------------------------------------------------
    // Main ALU combinational logic
    // -------------------------------------------------
    always @(*) begin
        case (alu_op)
            ALU_ADD:   y = a + b;
            ALU_SUB:   y = a - b;
            ALU_AND:   y = a & b;
            ALU_OR:    y = a | b;
            ALU_XOR:   y = a ^ b;
            ALU_SLT:   y = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            ALU_SLTU:  y = (a < b) ? 32'd1 : 32'd0;
            ALU_SLL:   y = a << b[4:0];
            ALU_SRL:   y = a >> b[4:0];
            ALU_SRA:   y = $signed(a) >>> b[4:0];
            ALU_COPYB: y = b;
            default:   y = 32'd0;
        endcase
    end

endmodule
