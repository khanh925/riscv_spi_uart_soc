// branch_unit.v - Branch / Jump decision unit for RV32I
// Decides whether the next PC should be PC + 4 or a branch/jump target.
// Inputs are mainly from the EX stage.

`timescale 1ns/1ps

module branch_unit (
    input  wire        branch_ex,       // 1 if instruction is branch
    input  wire        jump_ex,         // 1 if instruction is JAL/JALR
    input  wire [2:0]  funct3_ex,       // branch type: BEQ, BNE, BLT, BGE, BLTU, BGEU

    input  wire [31:0] pc_ex,           // PC of instruction in EX stage
    input  wire [31:0] rs1_val_ex,      // reserved for JALR target calculation
    input  wire [31:0] imm_ex,          // sign-extended immediate

    input  wire        zero,            // ALU comparison: rs1 == rs2
    input  wire        lt,              // signed comparison: rs1 < rs2
    input  wire        ltu,             // unsigned comparison: rs1 < rs2

    output reg         branch_taken_ex, // 1 if PC should change to target
    output reg  [31:0] pc_target_ex     // next PC target
);

    // -------------------------------------------------
    // Target address calculation
    // -------------------------------------------------
    wire [31:0] pc_plus4;
    wire [31:0] branch_tgt;
    wire [31:0] jump_tgt;

    assign pc_plus4   = pc_ex + 32'd4;
    assign branch_tgt = pc_ex + imm_ex;
    assign jump_tgt   = pc_ex + imm_ex;

    // Reserved for future JALR support:
    // wire [31:0] jalr_tgt = (rs1_val_ex + imm_ex) & 32'hFFFF_FFFE;

    reg cond;

    // -------------------------------------------------
    // Branch and jump decision logic
    // -------------------------------------------------
    always @(*) begin
        branch_taken_ex = 1'b0;
        pc_target_ex    = pc_plus4;
        cond            = 1'b0;

        if (branch_ex) begin
            case (funct3_ex)
                3'b000:  cond =  zero;   // BEQ
                3'b001:  cond = ~zero;   // BNE
                3'b100:  cond =  lt;     // BLT
                3'b101:  cond = ~lt;     // BGE
                3'b110:  cond =  ltu;    // BLTU
                3'b111:  cond = ~ltu;    // BGEU
                default: cond = 1'b0;
            endcase
        end

        // Priority: jump > branch > normal PC + 4
        if (jump_ex) begin
            branch_taken_ex = 1'b1;
            pc_target_ex    = jump_tgt;
        end else if (branch_ex && cond) begin
            branch_taken_ex = 1'b1;
            pc_target_ex    = branch_tgt;
        end
    end

endmodule
