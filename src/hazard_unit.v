// hazard_unit.v
// Simple load-use hazard detection unit for a 5-stage RISC-V pipeline
// Detects: LW in EX stage, next instruction in ID uses its result

`timescale 1ns/1ps

module hazard_unit (
    input  wire        ex_mem_read,  // instruction in EX is a load
    input  wire [4:0]  ex_rd,        // destination register of EX stage
    input  wire [4:0]  id_rs1,       // source register 1 in ID stage
    input  wire [4:0]  id_rs2,       // source register 2 in ID stage

    output wire        stall_if,     // stall IF stage
    output wire        stall_id,     // stall ID stage
    output wire        flush_ex      // insert bubble into ID/EX
);

    wire load_use_hazard;

    assign load_use_hazard =
        ex_mem_read &&
        (ex_rd != 5'd0) &&
        ((ex_rd == id_rs1) || (ex_rd == id_rs2));

    assign stall_if = load_use_hazard;
    assign stall_id = load_use_hazard;
    assign flush_ex = load_use_hazard;

endmodule
