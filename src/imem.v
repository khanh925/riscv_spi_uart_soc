// imem.v - Simple instruction ROM with hard-coded program
// No external program.hex file is required.

`timescale 1ns/1ps

module imem (
    input  wire [31:0] addr,    // PC from IF stage
    output reg  [31:0] instr    // instruction to IF stage
);

    // Word address: PC is byte-addressed, each instruction is 4 bytes
    wire [9:0] word_addr;

    assign word_addr = addr[11:2];

    always @(*) begin
        case (word_addr)

            // -------------------------------------------------
            // Example program:
            // Write data to UART/SPI memory-mapped addresses
            // -------------------------------------------------
            10'd0:  instr = 32'h4000_0537; // 0x00: lui  x10, 0x40000
            10'd1:  instr = 32'h0410_0593; // 0x04: addi x11, x0, 65
            10'd2:  instr = 32'h00b5_2023; // 0x08: sw   x11, 0(x10)

            10'd3:  instr = 32'h4000_0637; // 0x0C: lui  x12, 0x40000
            10'd4:  instr = 32'h0550_0693; // 0x10: addi x13, x0, 0x55
            10'd5:  instr = 32'h00d6_2823; // 0x14: sw   x13, 16(x12)
            10'd6:  instr = 32'h0010_0713; // 0x18: addi x14, x0, 1
            10'd7:  instr = 32'h00e6_2c23; // 0x1C: sw   x14, 24(x12)

            10'd8:  instr = 32'h0186_2783; // 0x20: lw   x15, 24(x12)
            10'd9:  instr = 32'h0027_f793; // 0x24: andi x15, x15, 2
            10'd10: instr = 32'hfe07_9ce3; // 0x28: bne  x15, x0, loop

            10'd11: instr = 32'h0146_2803; // 0x2C: lw   x16, 20(x12)
            10'd12: instr = 32'h00d8_0463; // 0x30: beq  x16, x13, done
            10'd13: instr = 32'hfedf_f06f; // 0x34: jal  x0, loop
            10'd14: instr = 32'h0000_006f; // 0x38: done: jal x0, done

            default: instr = 32'h0000_0013; // NOP: addi x0, x0, 0

        endcase
    end

endmodule
