// dmem.v - Simple data memory for RV32I

`timescale 1ns/1ps

module dmem (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] addr,       // byte address from CPU
    input  wire [31:0] wdata,
    output reg  [31:0] rdata
);

    // 256 words = 1 KB data memory
    // Word index = addr / 4 = addr[9:2]
    reg [31:0] mem [0:255];

    wire [7:0] index;
    integer i;

    assign index = addr[9:2];

    // -------------------------------------------------
    // Asynchronous read
    // -------------------------------------------------
    always @(*) begin
        if (mem_read) begin
            rdata = mem[index];
        end else begin
            rdata = 32'h0000_0000;
        end
    end

    // -------------------------------------------------
    // Synchronous write and reset
    // -------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 256; i = i + 1) begin
                mem[i] = 32'h0000_0000;
            end
        end else begin
            if (mem_write) begin
                mem[index] <= wdata;
            end
        end
    end

endmodule
