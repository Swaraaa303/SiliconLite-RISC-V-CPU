module tb_stall_bubble;

    logic clk;
    logic reset;
    logic if_stall;
    logic if_flush;
    logic id_ex_bubble;

    logic [31:0] if_pc;
    logic [31:0] if_instr;

    logic [31:0] id_pc;
    logic [31:0] id_instr;

    logic [31:0] id_rs1_data;
    logic [31:0] id_rs2_data;
    logic [31:0] id_imm;
    logic [4:0]  id_rs1, id_rs2, id_rd;
    logic [31:0] id_pc_in;
    logic [3:0]  id_alu_ctrl;
    logic id_alu_src, id_reg_write;
    logic id_mem_read, id_mem_write, id_mem_to_reg;
    logic id_branch, id_branch_ne;

    logic [31:0] ex_rs1_data, ex_rs2_data, ex_imm;
    logic [4:0] ex_rs1, ex_rs2, ex_rd;
    logic [31:0] ex_pc;
    logic [3:0] ex_alu_ctrl;
    logic ex_alu_src, ex_reg_write;
    logic ex_mem_read, ex_mem_write, ex_mem_to_reg;
    logic ex_branch, ex_branch_ne;

    logic [31:0] mem_alu_result, mem_store_data;
    logic [4:0] mem_rd;
    logic mem_reg_write, mem_mem_read, mem_mem_write, mem_mem_to_reg;

    logic [31:0] wb_read_data, wb_alu_result;
    logic [4:0] wb_rd;
    logic wb_reg_write, wb_mem_to_reg;

    logic [31:0] ex_alu_result, ex_store_data;
    logic [4:0] ex_rd_in;
    logic ex_reg_write_in, ex_mem_read_in;
    logic ex_mem_write_in, ex_mem_to_reg_in;

    logic [31:0] mem_read_data_in, mem_alu_result_in;
    logic [4:0] mem_rd_in;
    logic mem_reg_write_in, mem_mem_to_reg_in;

    pipeline_registers dut (
        .clk(clk),
        .reset(reset),

        .if_pc(if_pc),
        .if_instr(if_instr),
        .if_stall(if_stall),
        .if_flush(if_flush),

        .id_pc(id_pc),
        .id_instr(id_instr),

        .id_rs1_data(id_rs1_data),
        .id_rs2_data(id_rs2_data),
        .id_imm(id_imm),
        .id_rs1(id_rs1),
        .id_rs2(id_rs2),
        .id_rd(id_rd),
        .id_pc_in(id_pc_in),
        .id_alu_ctrl(id_alu_ctrl),
        .id_alu_src(id_alu_src),
        .id_reg_write(id_reg_write),
        .id_mem_read(id_mem_read),
        .id_mem_write(id_mem_write),
        .id_mem_to_reg(id_mem_to_reg),
        .id_branch(id_branch),
        .id_branch_ne(id_branch_ne),

        .id_ex_bubble(id_ex_bubble),

        .ex_rs1_data(ex_rs1_data),
        .ex_rs2_data(ex_rs2_data),
        .ex_imm(ex_imm),
        .ex_rs1(ex_rs1),
        .ex_rs2(ex_rs2),
        .ex_rd(ex_rd),
        .ex_pc(ex_pc),
        .ex_alu_ctrl(ex_alu_ctrl),
        .ex_alu_src(ex_alu_src),
        .ex_reg_write(ex_reg_write),
        .ex_mem_read(ex_mem_read),
        .ex_mem_write(ex_mem_write),
        .ex_mem_to_reg(ex_mem_to_reg),
        .ex_branch(ex_branch),
        .ex_branch_ne(ex_branch_ne),

        .ex_alu_result(ex_alu_result),
        .ex_store_data(ex_store_data),
        .ex_rd_in(ex_rd_in),
        .ex_reg_write_in(ex_reg_write_in),
        .ex_mem_read_in(ex_mem_read_in),
        .ex_mem_write_in(ex_mem_write_in),
        .ex_mem_to_reg_in(ex_mem_to_reg_in),

        .mem_alu_result(mem_alu_result),
        .mem_store_data(mem_store_data),
        .mem_rd(mem_rd),
        .mem_reg_write(mem_reg_write),
        .mem_mem_read(mem_mem_read),
        .mem_mem_write(mem_mem_write),
        .mem_mem_to_reg(mem_mem_to_reg),

        .mem_read_data_in(mem_read_data_in),
        .mem_alu_result_in(mem_alu_result_in),
        .mem_rd_in(mem_rd_in),
        .mem_reg_write_in(mem_reg_write_in),
        .mem_mem_to_reg_in(mem_mem_to_reg_in),

        .wb_read_data(wb_read_data),
        .wb_alu_result(wb_alu_result),
        .wb_rd(wb_rd),
        .wb_reg_write(wb_reg_write),
        .wb_mem_to_reg(wb_mem_to_reg)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        if_stall = 0;
        if_flush = 0;
        id_ex_bubble = 0;

        if_pc = 32'h00000010;
        if_instr = 32'h12345678;

        id_pc_in = 32'h00000020;
        id_rs1_data = 32'hAAAA0001;
        id_rs2_data = 32'hBBBB0002;
        id_imm = 32'h00000004;
        id_rs1 = 5'd1;
        id_rs2 = 5'd2;
        id_rd = 5'd5;
        id_alu_ctrl = 4'd0;
        id_alu_src = 0;
        id_reg_write = 1;
        id_mem_read = 0;
        id_mem_write = 0;
        id_mem_to_reg = 0;
        id_branch = 0;
        id_branch_ne = 0;

        ex_alu_result = 0;
        ex_store_data = 0;
        ex_rd_in = 0;
        ex_reg_write_in = 0;
        ex_mem_read_in = 0;
        ex_mem_write_in = 0;
        ex_mem_to_reg_in = 0;

        mem_read_data_in = 0;
        mem_alu_result_in = 0;
        mem_rd_in = 0;
        mem_reg_write_in = 0;
        mem_mem_to_reg_in = 0;

        #12;
        reset = 0;

        // Normal instruction enters ID/EX.
        @(negedge clk);
        id_ex_bubble = 0;

        @(posedge clk);
        #1;

        if (ex_rd !== 5'd5) begin
            $display("TEST 1 FAILED: normal instruction did not enter ID/EX");
            $finish;
        end

        $display("TEST 1 PASSED: normal instruction entered ID/EX");

        // Now insert a bubble.
        @(negedge clk);
        id_ex_bubble = 1;
        if_stall = 1;

        @(posedge clk);
        #1;

        if (ex_rd !== 5'd0 ||
            ex_reg_write !== 1'b0 ||
            ex_mem_read !== 1'b0 ||
            ex_mem_write !== 1'b0) begin
            $display("TEST 2 FAILED: bubble was not inserted");
            $finish;
        end

        $display("TEST 2 PASSED: load-use bubble inserted");

        $display("================================");
        $display("STALL/BUBBLE TESTS PASSED");
        $display("================================");

        $finish;
    end

endmodule
