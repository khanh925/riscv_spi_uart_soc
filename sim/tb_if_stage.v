`timescale 1ns/1ps

module tb_if_stage;

    reg clk;
    reg rst_n;

    reg        stall_if;
    reg [31:0] pc_next;

    wire [31:0] instr_if;
    wire [31:0] pc_curr;

    // Clock: 10ns period
    always #5 clk = ~clk;

    // DUT
    if_stage dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .stall_if (stall_if),
        .pc_next  (pc_next),
        .pc_curr  (pc_curr),
        .instr_if (instr_if)
    );

    // -------------------------------------------------
    // Helper task
    // -------------------------------------------------
    task expect_pc;
        input [31:0] exp;
        input [1023:0] msg;
        begin
            if (pc_curr !== exp) begin
                $display("FAIL: %s | pc_curr got=0x%08h exp=0x%08h", msg, pc_curr, exp);
                $finish;
            end else begin
                $display("PASS: %s | pc_curr=0x%08h instr_if=0x%08h", msg, pc_curr, instr_if);
            end
        end
    endtask

    // -------------------------------------------------
    // Test sequence
    // -------------------------------------------------
    initial begin
        $display("===== IF STAGE TEST START =====");

        // Dump waveform
        $dumpfile("tb_if_stage.vcd");
        $dumpvars(0, tb_if_stage);

        // Initial values
        clk      = 1'b0;
        rst_n    = 1'b0;
        stall_if = 1'b0;
        pc_next  = 32'h0000_0000;

        // During reset
        #2;
        expect_pc(32'h0000_0000, "During reset pc=0");

        // Release reset
        @(posedge clk);
        rst_n <= 1'b1;

        // 1) PC updates to 0x4
        pc_next  <= 32'h0000_0004;
        stall_if <= 1'b0;

        @(posedge clk);
        #1;
        expect_pc(32'h0000_0004, "PC updates to pc_next when not stalled");

        // 2) PC updates to 0x8
        pc_next <= 32'h0000_0008;

        @(posedge clk);
        #1;
        expect_pc(32'h0000_0008, "PC updates again to 0x8");

        // 3) Stall: PC must hold 0x8
        stall_if <= 1'b1;
        pc_next  <= 32'h0000_0010;

        @(posedge clk);
        #1;
        expect_pc(32'h0000_0008, "STALL=1, PC holds 0x8");

        // 4) Continue stall
        pc_next <= 32'h0000_00A0;

        @(posedge clk);
        #1;
        expect_pc(32'h0000_0008, "STALL still active, PC still holds 0x8");

        // 5) Release stall, PC takes latest pc_next
        stall_if <= 1'b0;

        @(posedge clk);
        #1;
        expect_pc(32'h0000_00A0, "Release stall, PC updates to latest pc_next");

        // 6) Asynchronous reset
        #3;
        rst_n <= 1'b0;
        #1;
        expect_pc(32'h0000_0000, "Async reset forces PC to 0");

        $display("===== ALL IF STAGE TESTS PASSED =====");
        $finish;
    end

endmodule
