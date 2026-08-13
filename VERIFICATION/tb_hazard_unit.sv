module tb_hazard_unit;

    logic [4:0] id_ex_rs1, id_ex_rs2;
    logic [4:0] ex_mem_rd, mem_wb_rd;
    logic       ex_mem_reg_write, mem_wb_reg_write;
    logic [4:0] if_id_rs1, if_id_rs2;
    logic [4:0] id_ex_rd;
    logic       id_ex_mem_read;

    logic [1:0] forward_a, forward_b;
    logic       stall;

    hazard_unit dut (
        .id_ex_rs1(id_ex_rs1),
        .id_ex_rs2(id_ex_rs2),
        .ex_mem_rd(ex_mem_rd),
        .ex_mem_reg_write(ex_mem_reg_write),
        .mem_wb_rd(mem_wb_rd),
        .mem_wb_reg_write(mem_wb_reg_write),
        .if_id_rs1(if_id_rs1),
        .if_id_rs2(if_id_rs2),
        .id_ex_rd(id_ex_rd),
        .id_ex_mem_read(id_ex_mem_read),
        .forward_a(forward_a),
        .forward_b(forward_b),
        .stall(stall)
    );

    integer errors;

    initial begin
        errors = 0;

        // TEST 1: No hazards
        id_ex_rs1 = 5'd1;
        id_ex_rs2 = 5'd2;
        ex_mem_rd = 5'd0;
        mem_wb_rd = 5'd0;
        ex_mem_reg_write = 1'b0;
        mem_wb_reg_write = 1'b0;
        if_id_rs1 = 5'd3;
        if_id_rs2 = 5'd4;
        id_ex_rd = 5'd0;
        id_ex_mem_read = 1'b0;

        #1;

        if (forward_a !== 2'b00 ||
            forward_b !== 2'b00 ||
            stall !== 1'b0) begin
            $display("TEST 1 FAILED");
            errors = errors + 1;
        end
        else begin
            $display("TEST 1 PASSED");
        end

        // TEST 2: EX/MEM forwarding to rs1
        ex_mem_rd = 5'd1;
        ex_mem_reg_write = 1'b1;

        #1;

        if (forward_a !== 2'b10) begin
            $display("TEST 2 FAILED");
            errors = errors + 1;
        end
        else begin
            $display("TEST 2 PASSED");
        end

        // TEST 3: MEM/WB forwarding to rs2
        ex_mem_rd = 5'd0;
        ex_mem_reg_write = 1'b0;
        mem_wb_rd = 5'd2;
        mem_wb_reg_write = 1'b1;

        #1;

        if (forward_b !== 2'b01) begin
            $display("TEST 3 FAILED");
            errors = errors + 1;
        end
        else begin
            $display("TEST 3 PASSED");
        end

        // TEST 4: Load-use hazard
        mem_wb_rd = 5'd0;
        mem_wb_reg_write = 1'b0;
        id_ex_rd = 5'd5;
        id_ex_mem_read = 1'b1;
        if_id_rs1 = 5'd5;
        if_id_rs2 = 5'd7;

        #1;

        if (stall !== 1'b1) begin
            $display("TEST 4 FAILED");
            errors = errors + 1;
        end
        else begin
            $display("TEST 4 PASSED");
        end

        if (errors == 0) begin
            $display("================================");
            $display("ALL HAZARD UNIT TESTS PASSED");
            $display("================================");
        end
        else begin
            $display("================================");
            $display("%0d HAZARD TEST(S) FAILED", errors);
            $display("================================");
        end

        $finish;
    end

endmodule
