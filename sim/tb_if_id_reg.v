`timescale 1ns/1ps

module tb_if_id_reg;

    // -------------------------------------------------
    // Clock / control
    // -------------------------------------------------
    reg clk;
    reg rst_n;
    reg stall;
    reg flush;

    // -------------------------------------------------
    // Inputs
    // -------------------------------------------------
    reg [31:0] pc_in;
    reg [31:0] instr_in;

    // -------------------------------------------------
    // Outputs
    // -------------------------------------------------
    wire [31:0] pc_out;
    wire [31:0] instr_out;

    localparam [31:0] NOP_INSTR = 32'h0000_0013;

    // -------------------------------------------------
    // DUT
    // -------------------------------------------------
    if_id_reg dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .stall     (stall),
        .flush     (flush),
        .pc_in     (pc_in),
        .instr_in  (instr_in),
        .pc_out    (pc_out),
        .instr_out (instr_out)
    );

    // Clock: 10ns period
    always #5 clk = ~clk;

    // -------------------------------------------------
    // Helper tasks
    // -------------------------------------------------
    task expect_nop_and_pc0;
        begin
            if (pc_out !== 32'h0000_0000 || instr_out !== NOP_INSTR) begin
                $display("FAIL @%0t: expected pc_out=0 and instr_out=NOP, got pc_out=%h instr_out=%h",
                         $time, pc_out, instr_out);
                $finish;
            end else begin
                $display("PASS @%0t: pc_out=0 and instr_out=NOP", $time);
            end
        end
    endtask

    task expect_values;
        input [31:0] e_pc;
        input [31:0] e_instr;
        begin
            if (pc_out !== e_pc || instr_out !== e_instr) begin
                $display("FAIL @%0t: expected pc_out=%h instr_out=%h, got pc_out=%h instr_out=%h",
                         $time, e_pc, e_instr, pc_out, instr_out);
                $finish;
            end else begin
                $display("PASS @%0t: pc_out=%h instr_out=%h", $time, pc_out, instr_out);
            end
        end
    endtask

    // -------------------------------------------------
    // Test sequence
    // -------------------------------------------------
    initial begin
        $display("===== IF/ID REGISTER TEST START =====");

        $dumpfile("tb_if_id_reg.vcd");
        $dumpvars(0, tb_if_id_reg);

        // Initial values
        clk      = 1'b0;
        rst_n    = 1'b0;
        stall    = 1'b0;
        flush    = 1'b0;
        pc_in    = 32'h0000_0000;
        instr_in = 32'h0000_0000;

        // 1) During reset
        #2;
        expect_nop_and_pc0();

        @(posedge clk);
        #1;
        expect_nop_and_pc0();

        // Release reset
        rst_n = 1'b1;

        // 2) Normal latch
        pc_in    = 32'h0000_1000;
        instr_in = 32'h00A0_8093;

        @(posedge clk);
        #1;
        expect_values(32'h0000_1000, 32'h00A0_8093);

        // 3) Stall: outputs must hold previous values
        stall    = 1'b1;
        pc_in    = 32'h0000_2000;
        instr_in = 32'h1234_5678;

        @(posedge clk);
        #1;
        expect_values(32'h0000_1000, 32'h00A0_8093);

        // 4) Flush priority over stall
        flush = 1'b1;

        @(posedge clk);
        #1;
        flush = 1'b0;
        expect_nop_and_pc0();

        // 5) Back to normal update
        stall    = 1'b0;
        pc_in    = 32'h0000_3000;
        instr_in = 32'h0010_0113;

        @(posedge clk);
        #1;
        expect_values(32'h0000_3000, 32'h0010_0113);

        // 6) Async reset mid-cycle
        #3;
        rst_n = 1'b0;
        #1;
        expect_nop_and_pc0();

        $display("===== ALL IF/ID REGISTER TESTS PASSED =====");
        $finish;
    end

endmodule
