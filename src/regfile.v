// regfile.v - Register file for RV32I

`timescale 1ns/1ps

module regfile #(
    parameter XLEN = 32
)(
    input  wire             clk,
    input  wire             rst_n,

    input  wire             we,        // write enable
    input  wire [4:0]       wa,        // write address
    input  wire [XLEN-1:0]  wd,        // write data

    input  wire [4:0]       ra1,       // read address 1
    input  wire [4:0]       ra2,       // read address 2
    output wire [XLEN-1:0]  rd1,       // read data 1
    output wire [XLEN-1:0]  rd2        // read data 2
);

    reg [XLEN-1:0] rf [31:0];
    integer i;

    // -------------------------------------------------
    // Synchronous write with asynchronous active-low reset
    // x0 is always kept at zero
    // -------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 32; i = i + 1) begin
                rf[i] = {XLEN{1'b0}};
            end
        end else begin
            if (we && (wa != 5'd0)) begin
                rf[wa] <= wd;
            end
        end
    end

    // -------------------------------------------------
    // Combinational read
    // Register x0 always returns zero
    // -------------------------------------------------
    wire [XLEN-1:0] rd1_raw;
    wire [XLEN-1:0] rd2_raw;

    assign rd1_raw = (ra1 == 5'd0) ? {XLEN{1'b0}} : rf[ra1];
    assign rd2_raw = (ra2 == 5'd0) ? {XLEN{1'b0}} : rf[ra2];

    // -------------------------------------------------
    // Write-through forwarding
    // If reading and writing the same register in the same cycle,
    // return the new write data.
    // -------------------------------------------------
    assign rd1 = (we && (wa == ra1) && (wa != 5'd0)) ? wd : rd1_raw;
    assign rd2 = (we && (wa == ra2) && (wa != 5'd0)) ? wd : rd2_raw;

endmodule
