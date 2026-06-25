`timescale 1ns/1ps

module tb_mem_wb_reg;

    // ----------------------------
    // Clock / control
    // ----------------------------
    reg clk;
    reg rst_n;
    reg stall;
    reg flush;

    // ----------------------------
    // Inputs from MEM
    // ----------------------------
    reg [31:0] alu_result_in;
    reg [31:0] dmem_rdata_in;
    reg [4:0]  rd_in;
    reg        mem_to_reg_in;
    reg        reg_write_in;

    // ----------------------------
    // Outputs to WB
    // ----------------------------
    wire [31:0] alu_result_out;
    wire [31:0] dmem_rdata_out;
    wire [4:0]  rd_out;
    wire        mem_to_reg_out;
    wire        reg_write_out;

    // ----------------------------
    // DUT
    // ----------------------------
    mem_wb_reg dut (
        .clk             (clk),
        .rst_n           (rst_n),
        .stall           (stall),
        .flush           (flush),

        .alu_result_in   (alu_result_in),
        .dmem_rdata_in   (dmem_rdata_in),
        .rd_in           (rd_in),
        .mem_to_reg_in   (mem_to_reg_in),
        .reg_write_in    (reg_write_in),

        .alu_result_out  (alu_result_out),
        .dmem_rdata_out  (dmem_rdata_out),
        .rd_out          (rd_out),
        .mem_to_reg_out  (mem_to_reg_out),
        .reg_write_out   (reg_write_out)
    );

    // Clock: 10ns period
    always #5 clk = ~clk;

    // ----------------------------
    // Helper: expect bubble
    // ----------------------------
    task expect_bubble;
        begin
            if (alu_result_out !== 32'h0000_0000 ||
                dmem_rdata_out !== 32'h0000_0000 ||
                rd_out         !== 5'd0 ||
                mem_to_reg_out !== 1'b0 ||
                reg_write_out  !== 1'b0) begin

                $display("FAIL @%0t: expected bubble, got alu=%h dmem=%h rd=%0d m2r=%b regw=%b",
                         $time, alu_result_out, dmem_rdata_out, rd_out,
                         mem_to_reg_out, reg_write_out);
                $finish;
            end else begin
                $display("PASS @%0t: bubble", $time);
            end
        end
    endtask

    // ----------------------------
    // Helper: expect exact values
    // ----------------------------
    task expect_values;
        input [31:0] e_alu;
        input [31:0] e_dmem;
        input [4:0]  e_rd;
        input        e_m2r;
        input        e_regw;
        begin
            if (alu_result_out !== e_alu ||
                dmem_rdata_out !== e_dmem ||
                rd_out         !== e_rd ||
                mem_to_reg_out !== e_m2r ||
                reg_write_out  !== e_regw) begin

                $display("FAIL @%0t: expected alu=%h dmem=%h rd=%0d m2r=%b regw=%b, got alu=%h dmem=%h rd=%0d m2r=%b regw=%b",
                         $time, e_alu, e_dmem, e_rd, e_m2r, e_regw,
                         alu_result_out, dmem_rdata_out, rd_out,
                         mem_to_reg_out, reg_write_out);
                $finish;
            end else begin
                $display("PASS @%0t: alu=%h dmem=%h rd=%0d m2r=%b regw=%b",
                         $time, alu_result_out, dmem_rdata_out, rd_out,
                         mem_to_reg_out, reg_write_out);
            end
        end
    endtask

    // ----------------------------
    // Test sequence
    // ----------------------------
    initial begin
        $display("===== MEM/WB REGISTER TEST START =====");

        $dumpfile("tb_mem_wb_reg.vcd");
        $dumpvars(0, tb_mem_wb_reg);

        // Initial values
        clk   = 1'b0;
        rst_n = 1'b0;
        stall = 1'b0;
        flush = 1'b0;

        alu_result_in = 32'h0000_0000;
        dmem_rdata_in = 32'h0000_0000;
        rd_in         = 5'd0;
        mem_to_reg_in = 1'b0;
        reg_write_in  = 1'b0;

        // 1) Reset => bubble
        #2;
        expect_bubble();

        @(posedge clk);
        #1;
        expect_bubble();

        // Release reset
        rst_n = 1'b1;

        @(posedge clk);
        #1;

        // 2) Normal latch vector A
        alu_result_in = 32'hDEAD_BEEF;
        dmem_rdata_in = 32'h1234_5678;
        rd_in         = 5'd10;
        mem_to_reg_in = 1'b1;
        reg_write_in  = 1'b1;

        @(posedge clk);
        #1;
        expect_values(32'hDEAD_BEEF, 32'h1234_5678, 5'd10, 1'b1, 1'b1);

        // 3) Stall: change inputs, outputs must hold vector A
        stall = 1'b1;
        alu_result_in = 32'hAAAA_BBBB;
        dmem_rdata_in = 32'hCCCC_DDDD;
        rd_in         = 5'd11;
        mem_to_reg_in = 1'b0;
        reg_write_in  = 1'b0;

        @(posedge clk);
        #1;
        expect_values(32'hDEAD_BEEF, 32'h1234_5678, 5'd10, 1'b1, 1'b1);

        // 4) Flush priority over stall
        flush = 1'b1;

        @(posedge clk);
        #1;
        flush = 1'b0;
        expect_bubble();

        // 5) Back to normal latch vector B
        stall = 1'b0;
        alu_result_in = 32'h0BAD_F00D;
        dmem_rdata_in = 32'hFEED_C0DE;
        rd_in         = 5'd31;
        mem_to_reg_in = 1'b0;
        reg_write_in  = 1'b1;

        @(posedge clk);
        #1;
        expect_values(32'h0BAD_F00D, 32'hFEED_C0DE, 5'd31, 1'b0, 1'b1);

        // 6) Async reset mid-cycle
        #3;
        rst_n = 1'b0;
        #1;
        expect_bubble();

        $display("===== ALL MEM/WB REGISTER TESTS PASSED =====");
        $finish;
    end

endmodule
