// if_stage.v - Instruction Fetch stage
// Holds PC and fetches instruction from instruction memory.

`timescale 1ns/1ps

module if_stage (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        stall_if,   // hold PC when stall_if = 1
    input  wire [31:0] pc_next,    // next PC from branch/jump logic
    output wire [31:0] pc_curr,    // current PC
    output wire [31:0] instr_if    // instruction from instruction memory
);

    // -------------------------------------------------
    // Program Counter
    // -------------------------------------------------
    pc u_pc (
        .clk     (clk),
        .rst_n   (rst_n),
        .stall   (stall_if),
        .pc_next (pc_next),
        .pc      (pc_curr)
    );

    // -------------------------------------------------
    // Instruction Memory
    // -------------------------------------------------
    imem u_imem (
        .addr  (pc_curr),
        .instr (instr_if)
    );

endmodule
