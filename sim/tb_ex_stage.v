`timescale 1ns/1ps

module tb_ex_stage;

    // =============================
    // DUT inputs
    // =============================
    reg  [31:0] pc_ex;
    reg  [31:0] rs1_val_ex;
    reg  [31:0] rs2_val_ex;
    reg  [31:0] imm_ex;

    reg  [4:0]  rd_ex;
    reg  [4:0]  rs1_addr_ex;
    reg  [4:0]  rs2_addr_ex;

    reg  [2:0]  funct3_ex;
    reg         funct7b5_ex;

    reg         alu_src_ex;
    reg         mem_to_reg_ex;
    reg         reg_write_ex;
    reg         mem_read_ex;
    reg         mem_write_ex;
    reg         branch_ex;
    reg         jump_ex;
    reg         is_auipc_ex;
    reg  [1:0]  alu_op_ex;

    reg  [31:0] exmem_alu_result;
    reg  [4:0]  exmem_rd;
    reg         exmem_reg_write;

    reg  [31:0] wb_data;
    reg  [4:0]  wb_rd;
    reg         wb_we;

    // =============================
    // DUT outputs
    // =============================
    wire [31:0] pc_ex_out;
    wire [31:0] alu_result_ex;
    wire [31:0] rs2_val_ex_out;
    wire [4:0]  rd_ex_out;

    wire        mem_to_reg_ex_out;
    wire        reg_write_ex_out;
    wire        mem_read_ex_out;
    wire        mem_write_ex_out;
    wire        branch_ex_out;
    wire        jump_ex_out;

    wire        branch_taken_ex;
    wire [31:0] pc_next;

    // =============================
    // DUT
    // =============================
    ex_stage dut (
        .pc_ex             (pc_ex),
        .rs1_val_ex        (rs1_val_ex),
        .rs2_val_ex        (rs2_val_ex),
        .imm_ex            (imm_ex),
        .rd_ex             (rd_ex),
        .rs1_addr_ex       (rs1_addr_ex),
        .rs2_addr_ex       (rs2_addr_ex),
        .funct3_ex         (funct3_ex),
        .funct7b5_ex       (funct7b5_ex),
        .alu_src_ex        (alu_src_ex),
        .mem_to_reg_ex     (mem_to_reg_ex),
        .reg_write_ex      (reg_write_ex),
        .mem_read_ex       (mem_read_ex),
        .mem_write_ex      (mem_write_ex),
        .branch_ex         (branch_ex),
        .jump_ex           (jump_ex),
        .is_auipc_ex       (is_auipc_ex),
        .alu_op_ex         (alu_op_ex),

        .exmem_alu_result  (exmem_alu_result),
        .exmem_rd          (exmem_rd),
        .exmem_reg_write   (exmem_reg_write),

        .wb_data           (wb_data),
        .wb_rd             (wb_rd),
        .wb_we             (wb_we),

        .pc_ex_out         (pc_ex_out),
        .alu_result_ex     (alu_result_ex),
        .rs2_val_ex_out    (rs2_val_ex_out),
        .rd_ex_out         (rd_ex_out),
        .mem_to_reg_ex_out (mem_to_reg_ex_out),
        .reg_write_ex_out  (reg_write_ex_out),
        .mem_read_ex_out   (mem_read_ex_out),
        .mem_write_ex_out  (mem_write_ex_out),
        .branch_ex_out     (branch_ex_out),
        .jump_ex_out       (jump_ex_out),

        .branch_taken_ex   (branch_taken_ex),
        .pc_next           (pc_next)
    );

    // =============================
    // Helper tasks
    // =============================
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

    task expect1;
        input got;
        input exp;
        input [1023:0] msg;
        begin
            if (got !== exp) begin
                $display("FAIL: %s | got=%b exp=%b", msg, got, exp);
                $finish;
            end else begin
                $display("PASS: %s | %b", msg, got);
            end
        end
    endtask

    // =============================
    // Test sequence
    // =============================
    initial begin
        $display("===== EX STAGE TEST START =====");

        $dumpfile("tb_ex_stage.vcd");
        $dumpvars(0, tb_ex_stage);

        // Init all signals
        pc_ex         = 32'h0000_0000;
        rs1_val_ex    = 32'h0000_0000;
        rs2_val_ex    = 32'h0000_0000;
        imm_ex        = 32'h0000_0000;

        rd_ex         = 5'd0;
        rs1_addr_ex   = 5'd0;
        rs2_addr_ex   = 5'd0;

        funct3_ex     = 3'b000;
        funct7b5_ex   = 1'b0;

        alu_src_ex    = 1'b0;
        mem_to_reg_ex = 1'b0;
        reg_write_ex  = 1'b0;
        mem_read_ex   = 1'b0;
        mem_write_ex  = 1'b0;
        branch_ex     = 1'b0;
        jump_ex       = 1'b0;
        is_auipc_ex   = 1'b0;
        alu_op_ex     = 2'b00;

        exmem_alu_result = 32'h0000_0000;
        exmem_rd         = 5'd0;
        exmem_reg_write  = 1'b0;

        wb_data = 32'h0000_0000;
        wb_rd   = 5'd0;
        wb_we   = 1'b0;

        #5;

        // ====================================================
        // TC1: ALU ADD, no forwarding
        // Expect 10 + 20 = 30
        // ====================================================
        alu_src_ex  = 1'b0;
        alu_op_ex   = 2'b00;
        is_auipc_ex = 1'b0;

        rs1_addr_ex = 5'd1;
        rs2_addr_ex = 5'd2;
        rs1_val_ex  = 32'd10;
        rs2_val_ex  = 32'd20;

        exmem_reg_write  = 1'b0;
        exmem_rd         = 5'd0;
        exmem_alu_result = 32'd0;

        wb_we   = 1'b0;
        wb_rd   = 5'd0;
        wb_data = 32'd0;

        #5;
        expect32(alu_result_ex, 32'd30, "TC1: ALU ADD no forwarding");

        // ====================================================
        // TC2: Forward A from EX/MEM
        // Expect A=40, B=5 => 45
        // ====================================================
        alu_src_ex  = 1'b0;
        alu_op_ex   = 2'b00;
        is_auipc_ex = 1'b0;

        rs1_addr_ex = 5'd3;
        rs2_addr_ex = 5'd4;
        rs1_val_ex  = 32'd111;
        rs2_val_ex  = 32'd5;

        exmem_rd         = 5'd3;
        exmem_reg_write  = 1'b1;
        exmem_alu_result = 32'd40;

        wb_we   = 1'b0;
        wb_rd   = 5'd0;
        wb_data = 32'd0;

        #5;
        expect32(alu_result_ex, 32'd45, "TC2: Forward A from EX/MEM");

        // ====================================================
        // TC3: Forward A from EX/MEM and B from WB
        // Expect A=40, B=7 => 47
        // ====================================================
        exmem_reg_write  = 1'b1;
        exmem_rd         = 5'd3;
        exmem_alu_result = 32'd40;

        wb_rd   = 5'd4;
        wb_we   = 1'b1;
        wb_data = 32'd7;

        #5;
        expect32(alu_result_ex, 32'd47, "TC3: Forward A=EX/MEM, B=WB");

        // Store data path should use forwarded B
        expect32(rs2_val_ex_out, 32'd7, "TC3: rs2_val_ex_out forwarded from WB");

        // ====================================================
        // TC4: ADDI, alu_src_ex = 1
        // Expect 12 + 8 = 20
        // ====================================================
        exmem_reg_write  = 1'b0;
        exmem_rd         = 5'd0;
        exmem_alu_result = 32'd0;

        wb_we   = 1'b0;
        wb_rd   = 5'd0;
        wb_data = 32'd0;

        is_auipc_ex = 1'b0;
        alu_src_ex  = 1'b1;
        alu_op_ex   = 2'b00;

        rs1_addr_ex = 5'd5;
        rs2_addr_ex = 5'd6;
        rs1_val_ex  = 32'd12;
        rs2_val_ex  = 32'd999;
        imm_ex      = 32'd8;

        #5;
        expect32(alu_result_ex, 32'd20, "TC4: ADDI rs1 + imm");

        // ====================================================
        // TC5: AUIPC, src_a = PC, src_b = imm
        // Expect 0x1000 + 16 = 0x1010
        // ====================================================
        pc_ex       = 32'h0000_1000;
        imm_ex      = 32'd16;
        is_auipc_ex = 1'b1;
        alu_src_ex  = 1'b1;
        alu_op_ex   = 2'b00;

        #5;
        expect32(alu_result_ex, 32'h0000_1010, "TC5: AUIPC PC + imm");

        // ====================================================
        // TC6: BEQ taken
        // Expect branch_taken_ex = 1, pc_next = pc + imm
        // ====================================================
        is_auipc_ex = 1'b0;
        alu_src_ex  = 1'b0;
        alu_op_ex   = 2'b01;

        exmem_reg_write = 1'b0;
        wb_we           = 1'b0;

        rs1_val_ex = 32'd9;
        rs2_val_ex = 32'd9;
        funct3_ex  = 3'b000; // BEQ
        branch_ex  = 1'b1;
        jump_ex    = 1'b0;

        pc_ex  = 32'h0000_2000;
        imm_ex = 32'd12;

        #5;
        expect1(branch_taken_ex, 1'b1, "TC6: BEQ taken");
        expect32(pc_next, 32'h0000_200C, "TC6: BEQ pc_next");

        // ====================================================
        // TC7: JAL
        // Expect branch_taken_ex = 1, pc_next = pc + imm
        // ====================================================
        branch_ex = 1'b0;
        jump_ex   = 1'b1;

        pc_ex  = 32'h0000_3000;
        imm_ex = 32'd20;

        #5;
        expect1(branch_taken_ex, 1'b1, "TC7: JAL taken");
        expect32(pc_next, 32'h0000_3014, "TC7: JAL pc_next");

        // ====================================================
        // TC8: Pass-through control signals
        // ====================================================
        rd_ex         = 5'd12;
        mem_to_reg_ex = 1'b1;
        reg_write_ex  = 1'b1;
        mem_read_ex   = 1'b1;
        mem_write_ex  = 1'b0;
        branch_ex     = 1'b0;
        jump_ex       = 1'b0;

        #5;
        expect32(pc_ex_out, pc_ex, "TC8: pc_ex_out pass-through");
        expect32({27'd0, rd_ex_out}, {27'd0, rd_ex}, "TC8: rd_ex_out pass-through");
        expect1(mem_to_reg_ex_out, 1'b1, "TC8: mem_to_reg pass-through");
        expect1(reg_write_ex_out, 1'b1, "TC8: reg_write pass-through");
        expect1(mem_read_ex_out, 1'b1, "TC8: mem_read pass-through");
        expect1(mem_write_ex_out, 1'b0, "TC8: mem_write pass-through");

        $display("===== ALL EX STAGE TESTS PASSED =====");
        $finish;
    end

endmodule
