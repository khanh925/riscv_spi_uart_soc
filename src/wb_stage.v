// wb_stage.v - Write-Back stage
// Selects data to write back to the register file.

`timescale 1ns/1ps

module wb_stage (
    // From MEM/WB pipeline register
    input  wire [31:0] alu_result_wb,
    input  wire [31:0] dmem_rdata_wb,
    input  wire [4:0]  rd_wb_in,
    input  wire        mem_to_reg_wb,
    input  wire        reg_write_wb_in,

    // To ID stage / register file write-back
    output wire        wb_we,
    output wire [4:0]  wb_rd,
    output wire [31:0] wb_data
);

    assign wb_data = mem_to_reg_wb ? dmem_rdata_wb : alu_result_wb;
    assign wb_rd   = rd_wb_in;
    assign wb_we   = reg_write_wb_in;

endmodule
