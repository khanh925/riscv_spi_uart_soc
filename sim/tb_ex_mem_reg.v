`timescale 1ns/1ps

module tb_ex_mem_reg;

    // --------------------------------------------------
    // Clock & control
    // --------------------------------------------------
    reg clk;
    reg rst_n;
    reg stall;
    reg flush;

    // --------------------------------------------------
    // Inputs to DUT
    // --------------------------------------------------
    reg [31:0] pc_in;
    reg [31:0] alu_result_in;
    reg [31:0] rs2_val_in;
    reg [4:0]  rd_in;

    reg        mem_to_reg_in;
    reg        reg_write_in;
    reg        mem_read_in;
    reg        mem_write_in;
    reg        branch_in;
    reg        jump_in;

    // --------------------------------------------------
    // Outputs from DUT
    // --------------------------------------------------
    wire [31:0] pc_out;
    wire [31:0] alu_result_out;
    wire [31:0] rs2_val_out;
    wire [4:0]  rd_out;

    wire        mem_to_reg_out;
    wire        reg_write_out;
    wire        mem_read_out;
    wire        mem_write_out;
    wire        branch_out;
    wire        jump_out;

    // --------------------------------------------------
    // DUT instance
    // --------------------------------------------------
    ex_mem_reg dut (
        .clk            (clk),
        .rst_n          (rst_n),
        .stall          (stall),
        .flush          (flush),

        .pc_in          (pc_in),
        .alu_result_in  (alu_result_in),
        .rs2_val_in     (rs2_val_in),
        .rd_in          (rd_in),
        .mem_to_reg_in  (mem_to_reg_in),
        .reg_write_in   (reg_write_in),
        .mem_read_in    (mem_read_in),
        .mem_write_in   (mem_write_in),
        .branch_in      (branch_in),
        .jump_in        (jump_in),

        .pc_out         (pc_out),
        .alu_result_out (alu_result_out),
        .rs2_val_out    (rs2_val_out),
        .rd_out         (rd_out),
        .mem_to_reg_out (mem_to_reg_out),
        .reg_write_out  (reg_write_out),
        .mem_read_out   (mem_read_out),
        .mem_write_out  (mem_write_out),
        .branch_out     (branch_out),
        .jump_out       (jump_out)
    );

    // Clock generation: 10ns period
    always #5 clk = ~clk;

    // --------------------------------------------------
    // Helper: drive input vector
    // --------------------------------------------------
    task drive_vec;
        input [31:0] d_pc;
        input [31:0] d_alu;
        input [31:0] d_rs2;
        input [4:0]  d_rd;
        input        d_m2r;
        input        d_regw;
        input        d_memr;
        input        d_memw;
        input        d_branch;
        input        d_jump;
        begin
            pc_in         = d_pc;
            alu_result_in = d_alu;
            rs2_val_in    = d_rs2;
            rd_in         = d_rd;
            mem_to_reg_in = d_m2r;
            reg_write_in  = d_regw;
            mem_read_in   = d_memr;
            mem_write_in  = d_memw;
            branch_in     = d_branch;
            jump_in       = d_jump;
        end
    endtask

    // --------------------------------------------------
    // Helper: expect bubble / zero outputs
    // --------------------------------------------------
    task expect_bubble;
        begin
            if (pc_out         !== 32'h0000_0000 ||
                alu_result_out !== 32'h0000_0000 ||
                rs2_val_out    !== 32'h0000_0000 ||
                rd_out         !== 5'd0 ||
                mem_to_reg_out !== 1'b0 ||
                reg_write_out  !== 1'b0 ||
                mem_read_out   !== 1'b0 ||
                mem_write_out  !== 1'b0 ||
                branch_out     !== 1'b0 ||
                jump_out       !== 1'b0) begin

                $display("FAIL @%0t: expected bubble", $time);
                $display("got pc=%h alu=%h rs2=%h rd=%0d m2r=%b regw=%b memr=%b memw=%b branch=%b jump=%b",
                         pc_out, alu_result_out, rs2_val_out, rd_out,
                         mem_to_reg_out, reg_write_out, mem_read_out,
                         mem_write_out, branch_out, jump_out);
                $finish;
            end else begin
                $display("PASS @%0t: bubble", $time);
            end
        end
    endtask

    // --------------------------------------------------
    // Helper: expect exact latched values
    // --------------------------------------------------
    task expect_latched;
        input [31:0] e_pc;
        input [31:0] e_alu;
        input [31:0] e_rs2;
        input [4:0]  e_rd;
        input        e_m2r;
        input        e_regw;
        input        e_memr;
        input        e_memw;
        input        e_branch;
        input        e_jump;
        begin
            if (pc_out         !== e_pc ||
                alu_result_out !== e_alu ||
                rs2_val_out    !== e_rs2 ||
                rd_out         !== e_rd ||
                mem_to_reg_out !== e_m2r ||
                reg_write_out  !== e_regw ||
                mem_read_out   !== e_memr ||
                mem_write_out  !== e_memw ||
                branch_out     !== e_branch ||
                jump_out       !== e_jump) begin

                $display("FAIL @%0t: latch mismatch", $time);
                $display("got pc=%h alu=%h rs2=%h rd=%0d m2r=%b regw=%b memr=%b memw=%b branch=%b jump=%b",
                         pc_out, alu_result_out, rs2_val_out, rd_out,
                         mem_to_reg_out, reg_write_out, mem_read_out,
                         mem_write_out, branch_out, jump_out);
                $finish;
            end else begin
                $display("PASS @%0t: latched pc=%h alu=%h rd=%0d",
                         $time, pc_out, alu_result_out, rd_out);
            end
        end
    endtask

    // --------------------------------------------------
    // Test sequence
    // --------------------------------------------------
    initial begin
        $display("===== EX/MEM REGISTER TEST START =====");

        $dumpfile("tb_ex_mem_reg.vcd");
        $dumpvars(0, tb_ex_mem_reg);

        clk   = 1'b0;
        rst_n = 1'b0;
        stall = 1'b0;
        flush = 1'b0;

        drive_vec(
            32'h0000_0000,
            32'h0000_0000,
            32'h0000_0000,
            5'd0,
            1'b0,
            1'b0,
            1'b0,
            1'b0,
            1'b0,
            1'b0
        );

        // 1) Reset -> bubble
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
        drive_vec(
            32'h0000_1000,
            32'hDEAD_BEEF,
            32'h1234_5678,
            5'd10,
            1'b1,
            1'b1,
            1'b1,
            1'b0,
            1'b0,
            1'b0
        );

        @(posedge clk);
        #1;
        expect_latched(
            32'h0000_1000,
            32'hDEAD_BEEF,
            32'h1234_5678,
            5'd10,
            1'b1,
            1'b1,
            1'b1,
            1'b0,
            1'b0,
            1'b0
        );

        // 3) Stall: change inputs, outputs must hold vector A
        stall = 1'b1;

        drive_vec(
            32'h0000_2000,
            32'hAAAA_BBBB,
            32'h8765_4321,
            5'd11,
            1'b0,
            1'b0,
            1'b0,
            1'b1,
            1'b1,
            1'b1
        );

        @(posedge clk);
        #1;
        expect_latched(
            32'h0000_1000,
            32'hDEAD_BEEF,
            32'h1234_5678,
            5'd10,
            1'b1,
            1'b1,
            1'b1,
            1'b0,
            1'b0,
            1'b0
        );

        // 4) Flush priority over stall
        flush = 1'b1;

        @(posedge clk);
        #1;
        flush = 1'b0;
        expect_bubble();

        // 5) Back to normal: latch vector B
        stall = 1'b0;

        drive_vec(
            32'h0000_3000,
            32'hCAFE_BABE,
            32'hFACE_0001,
            5'd12,
            1'b0,
            1'b1,
            1'b0,
            1'b1,
            1'b0,
            1'b1
        );

        @(posedge clk);
        #1;
        expect_latched(
            32'h0000_3000,
            32'hCAFE_BABE,
            32'hFACE_0001,
            5'd12,
            1'b0,
            1'b1,
            1'b0,
            1'b1,
            1'b0,
            1'b1
        );

        // 6) Async reset mid-run
        #3;
        rst_n = 1'b0;
        #1;
        expect_bubble();

        $display("===== ALL EX/MEM REGISTER TESTS PASSED =====");
        $finish;
    end

endmodule
