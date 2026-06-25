`timescale 1ns/1ps

module tb_id_stage;

    // =========================
    // Clock / Reset
    // =========================
    reg clk;
    reg rst_n;

    always #5 clk = ~clk;   // 10ns period

    // =========================
    // DUT inputs
    // =========================
    reg  [31:0] pc_id;
    reg  [31:0] instr_id;

    reg         wb_we;
    reg  [4:0]  wb_rd;
    reg  [31:0] wb_data;

    // =========================
    // DUT outputs
    // =========================
    wire [31:0] pc_id_out;
    wire [31:0] rs1_val_id;
    wire [31:0] rs2_val_id;
    wire [31:0] imm_id;
    wire [4:0]  rd_id;
    wire [4:0]  rs1_addr_id;
    wire [4:0]  rs2_addr_id;
    wire [2:0]  funct3_id;
    wire        funct7b5_id;

    wire        alu_src_id;
    wire        mem_to_reg_id;
    wire        reg_write_id;
    wire        mem_read_id;
    wire        mem_write_id;
    wire        branch_id;
    wire        jump_id;
    wire [1:0]  alu_op_id;
    wire        is_auipc_id;

    wire [31:0] dbg_rs1;
    wire [31:0] dbg_rs2;
    wire [31:0] dbg_imm;

    // =========================
    // DUT
    // =========================
    id_stage dut (
        .clk           (clk),
        .rst_n         (rst_n),

        .pc_id         (pc_id),
        .instr_id      (instr_id),

        .wb_we         (wb_we),
        .wb_rd         (wb_rd),
        .wb_data       (wb_data),

        .pc_id_out     (pc_id_out),
        .rs1_val_id    (rs1_val_id),
        .rs2_val_id    (rs2_val_id),
        .imm_id        (imm_id),
        .rd_id         (rd_id),
        .rs1_addr_id   (rs1_addr_id),
        .rs2_addr_id   (rs2_addr_id),
        .funct3_id     (funct3_id),
        .funct7b5_id   (funct7b5_id),

        .alu_src_id    (alu_src_id),
        .mem_to_reg_id (mem_to_reg_id),
        .reg_write_id  (reg_write_id),
        .mem_read_id   (mem_read_id),
        .mem_write_id  (mem_write_id),
        .branch_id     (branch_id),
        .jump_id       (jump_id),
        .alu_op_id     (alu_op_id),
        .is_auipc_id   (is_auipc_id),

        .dbg_rs1       (dbg_rs1),
        .dbg_rs2       (dbg_rs2),
        .dbg_imm       (dbg_imm)
    );

    // =========================
    // Helpers
    // =========================
    task expect32;
        input [31:0] got;
        input [31:0] exp;
        input [1023:0] msg;
        begin
            if (got !== exp) begin
                $display("FAIL: %s | got=0x%08h exp=0x%08h", msg, got, exp);
                $finish;
            end else begin
                $display("PASS: %s | 0x%08h", msg, got);
            end
        end
    endtask

    task expect5;
        input [4:0] got;
        input [4:0] exp;
        input [1023:0] msg;
        begin
            if (got !== exp) begin
                $display("FAIL: %s | got=%0d exp=%0d", msg, got, exp);
                $finish;
            end else begin
                $display("PASS: %s | %0d", msg, got);
            end
        end
    endtask

    task expect1;
        input got;
        input exp;
        input [1023:0] msg;
        begin
            if (got !== exp) begin
                $display("FAIL: %s | got=%0d exp=%0d", msg, got, exp);
                $finish;
            end else begin
                $display("PASS: %s | %0d", msg, got);
            end
        end
    endtask

    // =========================
    // RV32I instruction encoders
    // =========================
    function [31:0] enc_r;
        input [6:0] funct7;
        input [4:0] rs2;
        input [4:0] rs1;
        input [2:0] funct3;
        input [4:0] rd;
        input [6:0] opcode;
        begin
            enc_r = {funct7, rs2, rs1, funct3, rd, opcode};
        end
    endfunction

    function [31:0] enc_i;
        input [11:0] imm12;
        input [4:0] rs1;
        input [2:0] funct3;
        input [4:0] rd;
        input [6:0] opcode;
        begin
            enc_i = {imm12, rs1, funct3, rd, opcode};
        end
    endfunction

    function [31:0] enc_s;
        input [11:0] imm12;
        input [4:0] rs2;
        input [4:0] rs1;
        input [2:0] funct3;
        input [6:0] opcode;
        begin
            enc_s = {imm12[11:5], rs2, rs1, funct3, imm12[4:0], opcode};
        end
    endfunction

    function [31:0] enc_b;
        input [12:0] imm13;
        input [4:0]  rs2;
        input [4:0]  rs1;
        input [2:0]  funct3;
        input [6:0]  opcode;
        begin
            enc_b = {imm13[12], imm13[10:5], rs2, rs1, funct3, imm13[4:1], imm13[11], opcode};
        end
    endfunction

    function [31:0] enc_u;
        input [19:0] imm20;
        input [4:0]  rd;
        input [6:0]  opcode;
        begin
            enc_u = {imm20, rd, opcode};
        end
    endfunction

    function [31:0] enc_j;
        input [20:0] imm21;
        input [4:0]  rd;
        input [6:0]  opcode;
        begin
            enc_j = {imm21[20], imm21[10:1], imm21[11], imm21[19:12], rd, opcode};
        end
    endfunction

    // =========================
    // Test sequence
    // =========================
    initial begin
        $dumpfile("tb_id_stage.vcd");
        $dumpvars(0, tb_id_stage);

        clk      = 1'b0;
        rst_n    = 1'b0;

        pc_id    = 32'h0000_0000;
        instr_id = 32'h0000_0013;

        wb_we    = 1'b0;
        wb_rd    = 5'd0;
        wb_data  = 32'h0000_0000;

        repeat (2) @(posedge clk);
        #1;
        rst_n = 1'b1;

        $display("");
        $display("===== ID STAGE TEST START =====");
        $display("");

        // TC0: x0 must always be zero
        wb_we   <= 1'b1;
        wb_rd   <= 5'd0;
        wb_data <= 32'hDEAD_BEEF;
        @(posedge clk);
        #1;
        wb_we <= 1'b0;

        instr_id <= enc_i(12'd0, 5'd0, 3'b000, 5'd1, 7'b0010011);
        #1;
        expect32(rs1_val_id, 32'd0, "TC0: Read x0 must be 0");

        // TC1: write x5, read rs1
        wb_we   <= 1'b1;
        wb_rd   <= 5'd5;
        wb_data <= 32'h1111_2222;
        @(posedge clk);
        #1;
        wb_we <= 1'b0;

        instr_id <= enc_r(7'b0000000, 5'd0, 5'd5, 3'b000, 5'd1, 7'b0110011);
        #1;
        expect5(rs1_addr_id, 5'd5, "TC1: rs1_addr decoded");
        expect32(rs1_val_id, 32'h1111_2222, "TC1: rs1_val reflects WB-written x5");

        // TC2: write x6, read rs2
        wb_we   <= 1'b1;
        wb_rd   <= 5'd6;
        wb_data <= 32'h3333_4444;
        @(posedge clk);
        #1;
        wb_we <= 1'b0;

        instr_id <= enc_r(7'b0000000, 5'd6, 5'd5, 3'b000, 5'd7, 7'b0110011);
        #1;
        expect5(rs2_addr_id, 5'd6, "TC2: rs2_addr decoded");
        expect32(rs2_val_id, 32'h3333_4444, "TC2: rs2_val reflects WB-written x6");

        // TC3: I-type immediate sign extend
        instr_id <= enc_i(12'hFFF, 5'd5, 3'b000, 5'd1, 7'b0010011);
        #1;
        expect5(rd_id, 5'd1, "TC3: rd decoded");
        expect32(imm_id, 32'hFFFF_FFFF, "TC3: imm_gen I-type sign-extend -1");

        // TC4: S-type immediate
        instr_id <= enc_s(12'd8, 5'd6, 5'd5, 3'b010, 7'b0100011);
        #1;
        expect5(rs1_addr_id, 5'd5, "TC4: rs1 decoded");
        expect5(rs2_addr_id, 5'd6, "TC4: rs2 decoded");
        expect32(imm_id, 32'd8, "TC4: imm_gen S-type = 8");

        // TC5: B-type immediate
        instr_id <= enc_b(13'd16, 5'd6, 5'd5, 3'b000, 7'b1100011);
        #1;
        expect1(branch_id, 1'b1, "TC5: branch_id asserted");
        expect32(imm_id, 32'd16, "TC5: imm_gen B-type = 16");

        // TC6: AUIPC
        instr_id <= enc_u(20'h00012, 5'd10, 7'b0010111);
        #1;
        expect1(is_auipc_id, 1'b1, "TC6: is_auipc asserted");
        expect5(rd_id, 5'd10, "TC6: rd decoded");
        expect32(imm_id, 32'h0001_2000, "TC6: imm_gen U-type");

        // TC7: JAL
        instr_id <= enc_j(21'd32, 5'd1, 7'b1101111);
        #1;
        expect1(jump_id, 1'b1, "TC7: jump_id asserted");
        expect32(imm_id, 32'd32, "TC7: imm_gen J-type = 32");

        // TC8: funct7 bit 5 extraction
        instr_id <= enc_r(7'b0100000, 5'd6, 5'd5, 3'b000, 5'd7, 7'b0110011);
        #1;
        expect1(funct7b5_id, 1'b1, "TC8: funct7b5_id = 1 for SUB");

        $display("");
        $display("===== ALL ID STAGE TESTS PASSED =====");
        $display("");

        $finish;
    end

endmodule
