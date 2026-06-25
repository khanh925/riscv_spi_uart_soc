`timescale 1ns/1ps

module tb_id_ex_reg;

    // ----------------------------
    // Clock / control
    // ----------------------------
    reg clk;
    reg rst_n;
    reg stall;
    reg flush;

    // ----------------------------
    // Inputs from ID
    // ----------------------------
    reg [31:0] pc_in;
    reg [31:0] rs1_in;
    reg [31:0] rs2_in;
    reg [31:0] imm_in;

    reg [4:0] rd_in;
    reg [4:0] rs1_addr_in;
    reg [4:0] rs2_addr_in;

    reg [2:0] funct3_in;
    reg       funct7b5_in;

    reg       alu_src_in;
    reg       mem_to_reg_in;
    reg       reg_write_in;
    reg       mem_read_in;
    reg       mem_write_in;
    reg       branch_in;
    reg       jump_in;
    reg       is_auipc_in;
    reg [1:0] alu_op_in;

    // ----------------------------
    // Outputs to EX
    // ----------------------------
    wire [31:0] pc_out;
    wire [31:0] rs1_out;
    wire [31:0] rs2_out;
    wire [31:0] imm_out;

    wire [4:0] rd_out;
    wire [4:0] rs1_addr_out;
    wire [4:0] rs2_addr_out;

    wire [2:0] funct3_out;
    wire       funct7b5_out;

    wire       alu_src_out;
    wire       mem_to_reg_out;
    wire       reg_write_out;
    wire       mem_read_out;
    wire       mem_write_out;
    wire       branch_out;
    wire       jump_out;
    wire       is_auipc_out;
    wire [1:0] alu_op_out;

    // ----------------------------
    // DUT
    // ----------------------------
    id_ex_reg dut (
        .clk            (clk),
        .rst_n          (rst_n),
        .stall          (stall),
        .flush          (flush),

        .pc_in          (pc_in),
        .rs1_in         (rs1_in),
        .rs2_in         (rs2_in),
        .imm_in         (imm_in),
        .rd_in          (rd_in),
        .rs1_addr_in    (rs1_addr_in),
        .rs2_addr_in    (rs2_addr_in),
        .funct3_in      (funct3_in),
        .funct7b5_in    (funct7b5_in),
        .alu_src_in     (alu_src_in),
        .mem_to_reg_in  (mem_to_reg_in),
        .reg_write_in   (reg_write_in),
        .mem_read_in    (mem_read_in),
        .mem_write_in   (mem_write_in),
        .branch_in      (branch_in),
        .jump_in        (jump_in),
        .is_auipc_in    (is_auipc_in),
        .alu_op_in      (alu_op_in),

        .pc_out         (pc_out),
        .rs1_out        (rs1_out),
        .rs2_out        (rs2_out),
        .imm_out        (imm_out),
        .rd_out         (rd_out),
        .rs1_addr_out   (rs1_addr_out),
        .rs2_addr_out   (rs2_addr_out),
        .funct3_out     (funct3_out),
        .funct7b5_out   (funct7b5_out),
        .alu_src_out    (alu_src_out),
        .mem_to_reg_out (mem_to_reg_out),
        .reg_write_out  (reg_write_out),
        .mem_read_out   (mem_read_out),
        .mem_write_out  (mem_write_out),
        .branch_out     (branch_out),
        .jump_out       (jump_out),
        .is_auipc_out   (is_auipc_out),
        .alu_op_out     (alu_op_out)
    );

    // Clock: 10ns period
    always #5 clk = ~clk;

    // ----------------------------
    // Helper: drive input vector
    // ----------------------------
    task drive_vec;
        input [31:0] d_pc;
        input [31:0] d_rs1;
        input [31:0] d_rs2;
        input [31:0] d_imm;
        input [4:0]  d_rd;
        input [4:0]  d_rs1a;
        input [4:0]  d_rs2a;
        input [2:0]  d_f3;
        input        d_f7b5;
        input        d_alu_src;
        input        d_m2r;
        input        d_regw;
        input        d_memr;
        input        d_memw;
        input        d_br;
        input        d_jp;
        input        d_auipc;
        input [1:0]  d_aluop;
        begin
            pc_in         = d_pc;
            rs1_in        = d_rs1;
            rs2_in        = d_rs2;
            imm_in        = d_imm;
            rd_in         = d_rd;
            rs1_addr_in   = d_rs1a;
            rs2_addr_in   = d_rs2a;
            funct3_in     = d_f3;
            funct7b5_in   = d_f7b5;
            alu_src_in    = d_alu_src;
            mem_to_reg_in = d_m2r;
            reg_write_in  = d_regw;
            mem_read_in   = d_memr;
            mem_write_in  = d_memw;
            branch_in     = d_br;
            jump_in       = d_jp;
            is_auipc_in   = d_auipc;
            alu_op_in     = d_aluop;
        end
    endtask

    // ----------------------------
    // Helper: expect bubble
    // ----------------------------
    task expect_bubble;
        begin
            if (pc_out         !== 32'h0000_0000 ||
                rs1_out        !== 32'h0000_0000 ||
                rs2_out        !== 32'h0000_0000 ||
                imm_out        !== 32'h0000_0000 ||
                rd_out         !== 5'd0 ||
                rs1_addr_out   !== 5'd0 ||
                rs2_addr_out   !== 5'd0 ||
                funct3_out     !== 3'd0 ||
                funct7b5_out   !== 1'b0 ||
                alu_src_out    !== 1'b0 ||
                mem_to_reg_out !== 1'b0 ||
                reg_write_out  !== 1'b0 ||
                mem_read_out   !== 1'b0 ||
                mem_write_out  !== 1'b0 ||
                branch_out     !== 1'b0 ||
                jump_out       !== 1'b0 ||
                is_auipc_out   !== 1'b0 ||
                alu_op_out     !== 2'b00) begin

                $display("FAIL @%0t: expected BUBBLE", $time);
                $display("got pc=%h rd=%0d regW=%b memR=%b memW=%b branch=%b jump=%b auipc=%b aluop=%b",
                         pc_out, rd_out, reg_write_out, mem_read_out, mem_write_out,
                         branch_out, jump_out, is_auipc_out, alu_op_out);
                $finish;
            end else begin
                $display("PASS @%0t: bubble", $time);
            end
        end
    endtask

    // ----------------------------
    // Helper: expect exact values
    // ----------------------------
    task expect_latched;
        input [31:0] e_pc;
        input [31:0] e_rs1;
        input [31:0] e_rs2;
        input [31:0] e_imm;
        input [4:0]  e_rd;
        input [4:0]  e_rs1a;
        input [4:0]  e_rs2a;
        input [2:0]  e_f3;
        input        e_f7b5;
        input        e_alu_src;
        input        e_m2r;
        input        e_regw;
        input        e_memr;
        input        e_memw;
        input        e_br;
        input        e_jp;
        input        e_auipc;
        input [1:0]  e_aluop;
        begin
            if (pc_out         !== e_pc ||
                rs1_out        !== e_rs1 ||
                rs2_out        !== e_rs2 ||
                imm_out        !== e_imm ||
                rd_out         !== e_rd ||
                rs1_addr_out   !== e_rs1a ||
                rs2_addr_out   !== e_rs2a ||
                funct3_out     !== e_f3 ||
                funct7b5_out   !== e_f7b5 ||
                alu_src_out    !== e_alu_src ||
                mem_to_reg_out !== e_m2r ||
                reg_write_out  !== e_regw ||
                mem_read_out   !== e_memr ||
                mem_write_out  !== e_memw ||
                branch_out     !== e_br ||
                jump_out       !== e_jp ||
                is_auipc_out   !== e_auipc ||
                alu_op_out     !== e_aluop) begin

                $display("FAIL @%0t: latch mismatch", $time);
                $display("got pc=%h rs1=%h rs2=%h imm=%h rd=%0d rs1a=%0d rs2a=%0d f3=%0d f7=%b alu_src=%b m2r=%b regw=%b memr=%b memw=%b br=%b jp=%b auipc=%b aluop=%b",
                         pc_out, rs1_out, rs2_out, imm_out, rd_out, rs1_addr_out, rs2_addr_out,
                         funct3_out, funct7b5_out, alu_src_out, mem_to_reg_out, reg_write_out,
                         mem_read_out, mem_write_out, branch_out, jump_out, is_auipc_out, alu_op_out);
                $finish;
            end else begin
                $display("PASS @%0t: latched pc=%h rd=%0d", $time, pc_out, rd_out);
            end
        end
    endtask

    // ----------------------------
    // Main test
    // ----------------------------
    initial begin
        $display("===== ID/EX REGISTER TEST START =====");

        $dumpfile("tb_id_ex_reg.vcd");
        $dumpvars(0, tb_id_ex_reg);

        clk   = 1'b0;
        rst_n = 1'b0;
        stall = 1'b0;
        flush = 1'b0;

        drive_vec(
            32'h0000_0000, 32'h0000_0000, 32'h0000_0000, 32'h0000_0000,
            5'd0, 5'd0, 5'd0,
            3'd0,
            1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0,
            2'b00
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
            32'h0000_1000, 32'h1111_1111, 32'h2222_2222, 32'h0000_00AA,
            5'd10, 5'd1, 5'd2,
            3'b010,
            1'b1,
            1'b1,
            1'b0,
            1'b1,
            1'b0,
            1'b0,
            1'b0,
            1'b0,
            1'b1,
            2'b10
        );

        @(posedge clk);
        #1;
        expect_latched(
            32'h0000_1000, 32'h1111_1111, 32'h2222_2222, 32'h0000_00AA,
            5'd10, 5'd1, 5'd2,
            3'b010,
            1'b1, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1,
            2'b10
        );

        // 3) Stall: outputs must hold vector A
        stall = 1'b1;

        drive_vec(
            32'h0000_2000, 32'hAAAA_AAAA, 32'hBBBB_BBBB, 32'h0000_00BB,
            5'd11, 5'd3, 5'd4,
            3'b111,
            1'b0,
            1'b0,
            1'b1,
            1'b0,
            1'b1,
            1'b1,
            1'b1,
            1'b1,
            1'b0,
            2'b01
        );

        @(posedge clk);
        #1;
        expect_latched(
            32'h0000_1000, 32'h1111_1111, 32'h2222_2222, 32'h0000_00AA,
            5'd10, 5'd1, 5'd2,
            3'b010,
            1'b1, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1,
            2'b10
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
            32'h0000_3000, 32'h3333_3333, 32'h4444_4444, 32'h0000_00CC,
            5'd12, 5'd5, 5'd6,
            3'b001,
            1'b0,
            1'b0,
            1'b1,
            1'b1,
            1'b1,
            1'b0,
            1'b1,
            1'b0,
            1'b0,
            2'b00
        );

        @(posedge clk);
        #1;
        expect_latched(
            32'h0000_3000, 32'h3333_3333, 32'h4444_4444, 32'h0000_00CC,
            5'd12, 5'd5, 5'd6,
            3'b001,
            1'b0, 1'b0, 1'b1, 1'b1, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0,
            2'b00
        );

        // 6) Async reset mid-run
        #3;
        rst_n = 1'b0;
        #1;
        expect_bubble();

        $display("===== ALL ID/EX REGISTER TESTS PASSED =====");
        $finish;
    end

endmodule
