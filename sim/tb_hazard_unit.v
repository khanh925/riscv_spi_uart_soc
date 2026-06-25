`timescale 1ns/1ps

module tb_hazard_unit;

    // ----------------------------
    // DUT inputs
    // ----------------------------
    reg        ex_mem_read;
    reg [4:0]  ex_rd;
    reg [4:0]  id_rs1;
    reg [4:0]  id_rs2;

    // ----------------------------
    // DUT outputs
    // ----------------------------
    wire stall_if;
    wire stall_id;
    wire flush_ex;

    // ----------------------------
    // DUT
    // ----------------------------
    hazard_unit dut (
        .ex_mem_read (ex_mem_read),
        .ex_rd       (ex_rd),
        .id_rs1      (id_rs1),
        .id_rs2      (id_rs2),
        .stall_if    (stall_if),
        .stall_id    (stall_id),
        .flush_ex    (flush_ex)
    );

    // ----------------------------
    // Helper task
    // ----------------------------
    task apply_and_check;
        input       t_ex_mem_read;
        input [4:0] t_ex_rd;
        input [4:0] t_id_rs1;
        input [4:0] t_id_rs2;
        input       exp_hazard;
        begin
            ex_mem_read = t_ex_mem_read;
            ex_rd       = t_ex_rd;
            id_rs1      = t_id_rs1;
            id_rs2      = t_id_rs2;

            #1;

            if ({stall_if, stall_id, flush_ex} !== {exp_hazard, exp_hazard, exp_hazard}) begin
                $display("FAIL @%0t: ex_mem_read=%0b ex_rd=%0d id_rs1=%0d id_rs2=%0d | got=%b%b%b exp=%b%b%b",
                         $time,
                         ex_mem_read, ex_rd, id_rs1, id_rs2,
                         stall_if, stall_id, flush_ex,
                         exp_hazard, exp_hazard, exp_hazard);
                $finish;
            end else begin
                $display("PASS @%0t: ex_mem_read=%0b ex_rd=%0d id_rs1=%0d id_rs2=%0d | hazard=%0b",
                         $time,
                         ex_mem_read, ex_rd, id_rs1, id_rs2,
                         exp_hazard);
            end
        end
    endtask

    // ----------------------------
    // Test sequence
    // ----------------------------
    initial begin
        $display("===== HAZARD UNIT TEST START =====");

        $dumpfile("tb_hazard_unit.vcd");
        $dumpvars(0, tb_hazard_unit);

        // Initial values
        ex_mem_read = 1'b0;
        ex_rd       = 5'd0;
        id_rs1      = 5'd0;
        id_rs2      = 5'd0;

        // 1) Not a load -> no hazard
        apply_and_check(1'b0, 5'd5,  5'd5,  5'd0,  1'b0);

        // 2) Load but rd = x0 -> no hazard
        apply_and_check(1'b1, 5'd0,  5'd0,  5'd0,  1'b0);
        apply_and_check(1'b1, 5'd0,  5'd3,  5'd4,  1'b0);

        // 3) Load and rd matches rs1 -> hazard
        apply_and_check(1'b1, 5'd7,  5'd7,  5'd2,  1'b1);

        // 4) Load and rd matches rs2 -> hazard
        apply_and_check(1'b1, 5'd9,  5'd1,  5'd9,  1'b1);

        // 5) Load and rd matches both -> hazard
        apply_and_check(1'b1, 5'd12, 5'd12, 5'd12, 1'b1);

        // 6) Load but no match -> no hazard
        apply_and_check(1'b1, 5'd8,  5'd3,  5'd4,  1'b0);

        // 7) rs1/rs2 are x0, rd not zero -> no hazard
        apply_and_check(1'b1, 5'd6,  5'd0,  5'd0,  1'b0);

        // 8) Extra checks
        apply_and_check(1'b1, 5'd31, 5'd31, 5'd0,  1'b1);
        apply_and_check(1'b1, 5'd30, 5'd1,  5'd30, 1'b1);
        apply_and_check(1'b0, 5'd30, 5'd30, 5'd30, 1'b0);

        $display("===== ALL HAZARD UNIT TESTS PASSED =====");
        $finish;
    end

endmodule
