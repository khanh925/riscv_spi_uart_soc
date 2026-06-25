`timescale 1ns/1ps

module tb_wb_stage;

    // ----------------------------
    // Inputs
    // ----------------------------
    reg [31:0] alu_result_wb;
    reg [31:0] dmem_rdata_wb;
    reg [4:0]  rd_wb_in;
    reg        mem_to_reg_wb;
    reg        reg_write_wb_in;

    // ----------------------------
    // Outputs
    // ----------------------------
    wire        wb_we;
    wire [4:0]  wb_rd;
    wire [31:0] wb_data;

    // ----------------------------
    // DUT
    // ----------------------------
    wb_stage dut (
        .alu_result_wb   (alu_result_wb),
        .dmem_rdata_wb   (dmem_rdata_wb),
        .rd_wb_in        (rd_wb_in),
        .mem_to_reg_wb   (mem_to_reg_wb),
        .reg_write_wb_in (reg_write_wb_in),

        .wb_we           (wb_we),
        .wb_rd           (wb_rd),
        .wb_data         (wb_data)
    );

    // ----------------------------
    // Helper: check expected output
    // ----------------------------
    task check;
        input [31:0] e_data;
        input [4:0]  e_rd;
        input        e_we;
        begin
            #1;

            if (wb_data !== e_data || wb_rd !== e_rd || wb_we !== e_we) begin
                $display("FAIL @%0t: expected data=%h rd=%0d we=%b | got data=%h rd=%0d we=%b",
                         $time, e_data, e_rd, e_we, wb_data, wb_rd, wb_we);
                $finish;
            end else begin
                $display("PASS @%0t: data=%h rd=%0d we=%b",
                         $time, wb_data, wb_rd, wb_we);
            end
        end
    endtask

    // ----------------------------
    // Test sequence
    // ----------------------------
    initial begin
        $display("===== WB STAGE TEST START =====");

        $dumpfile("tb_wb_stage.vcd");
        $dumpvars(0, tb_wb_stage);

        // Case 1: mem_to_reg = 0, select ALU result
        alu_result_wb   = 32'hDEAD_BEEF;
        dmem_rdata_wb   = 32'h1234_5678;
        rd_wb_in        = 5'd10;
        mem_to_reg_wb   = 1'b0;
        reg_write_wb_in = 1'b1;

        check(32'hDEAD_BEEF, 5'd10, 1'b1);

        // Case 2: mem_to_reg = 1, select data memory result
        mem_to_reg_wb = 1'b1;

        check(32'h1234_5678, 5'd10, 1'b1);

        // Case 3: reg_write = 0, wb_we must be 0
        reg_write_wb_in = 1'b0;

        check(32'h1234_5678, 5'd10, 1'b0);

        // Case 4: change rd and data, select ALU result
        alu_result_wb   = 32'h0BAD_F00D;
        dmem_rdata_wb   = 32'hFEED_C0DE;
        rd_wb_in        = 5'd31;
        mem_to_reg_wb   = 1'b0;
        reg_write_wb_in = 1'b1;

        check(32'h0BAD_F00D, 5'd31, 1'b1);

        // Case 5: select data memory result again
        mem_to_reg_wb = 1'b1;

        check(32'hFEED_C0DE, 5'd31, 1'b1);

        $display("===== ALL WB STAGE TESTS PASSED =====");
        $finish;
    end

endmodule
