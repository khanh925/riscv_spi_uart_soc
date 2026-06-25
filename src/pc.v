// pc.v - Program Counter with stall support

`timescale 1ns/1ps

module pc (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        stall,
    input  wire [31:0] pc_next,
    output reg  [31:0] pc
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc <= 32'h0000_0000;
        end else if (!stall) begin
            pc <= pc_next;
        end
        // If stall = 1, keep current PC value
    end

endmodule
