module tb_lw_sw;

    logic clk;
    logic reset;

    logic [31:0] debug_pc;
    logic [31:0] debug_wb_data;
    logic [4:0]  debug_wb_rd;
    logic        debug_wb_we;

    riscv_core dut (
        .clk           (clk),
        .reset         (reset),
        .debug_pc      (debug_pc),
        .debug_wb_data (debug_wb_data),
        .debug_wb_rd   (debug_wb_rd),
        .debug_wb_we   (debug_wb_we)
    );

    always #5 clk = ~clk;

    // ---------------------------------------------------------
    // RISC-V instruction encoders
    // ---------------------------------------------------------

    function automatic [31:0] addi(
        input [4:0] rd,
        input [4:0] rs1,
        input integer imm
    );
        addi = {imm[11:0], rs1, 3'b000, rd, 7'b0010011};
    endfunction

    function automatic [31:0] lw(
        input [4:0] rd,
        input [4:0] rs1,
        input integer imm
    );
        lw = {imm[11:0], rs1, 3'b010, rd, 7'b0000011};
    endfunction

    function automatic [31:0] sw(
        input [4:0] rs2,
        input [4:0] rs1,
        input integer imm
    );
        sw = {
            imm[11:5],
            rs2,
            rs1,
            3'b010,
            imm[4:0],
            7'b0100011
        };
    endfunction

    function automatic [31:0] add(
        input [4:0] rd,
        input [4:0] rs1,
        input [4:0] rs2
    );
        add = {
            7'b0000000,
            rs2,
            rs1,
            3'b000,
            rd,
            7'b0110011
        };
    endfunction

    integer i;

    initial begin
        clk = 1'b0;
        reset = 1'b1;

        // -----------------------------------------------------
        // Program
        // -----------------------------------------------------

        // x1 = 100
        dut.if_unit.imem.mem[0] = addi(5'd1, 5'd0, 100);

        // x2 = 42
        dut.if_unit.imem.mem[1] = addi(5'd2, 5'd0, 42);

        // MEM[100] = x2
        dut.if_unit.imem.mem[2] = sw(5'd2, 5'd1, 0);

        // x3 = MEM[100]
        dut.if_unit.imem.mem[3] = lw(5'd3, 5'd1, 0);

        // x4 = x3 + x2
        // This immediately follows LW and should cause
        // a load-use stall/bubble.
        dut.if_unit.imem.mem[4] =
            add(5'd4, 5'd3, 5'd2);

        // NOPs
        for (i = 5; i < 256; i = i + 1)
            dut.if_unit.imem.mem[i] = 32'h00000013;

        // -----------------------------------------------------
        // Reset
        // -----------------------------------------------------

        #12;
        reset = 1'b0;

        // Let the pipeline execute and drain.
        #220;

        $display("");
        $display("========================================");
        $display("LOAD/STORE + HAZARD TEST");
        $display("========================================");

        // -----------------------------------------------------
        // Check memory
        // Address 100 -> index 25
        // -----------------------------------------------------

        if (dut.mem_unit.dmem.mem[25] !== 32'd42) begin
            $display(
                "FAIL: MEM[100] = %0d, expected 42",
                dut.mem_unit.dmem.mem[25]
            );
            $finish;
        end

        $display("PASS: SW stored 42 at memory address 100");

        // -----------------------------------------------------
        // Check registers
        // -----------------------------------------------------

        if (dut.id_unit.regfile_inst.regs[1] !== 32'd100) begin
            $display("FAIL: x1 = %0d, expected 100",
                     dut.id_unit.regfile_inst.regs[1]);
            $finish;
        end

        if (dut.id_unit.regfile_inst.regs[2] !== 32'd42) begin
            $display("FAIL: x2 = %0d, expected 42",
                     dut.id_unit.regfile_inst.regs[2]);
            $finish;
        end

        if (dut.id_unit.regfile_inst.regs[3] !== 32'd42) begin
            $display("FAIL: x3 = %0d, expected 42",
                     dut.id_unit.regfile_inst.regs[3]);
            $finish;
        end

        if (dut.id_unit.regfile_inst.regs[4] !== 32'd84) begin
            $display("FAIL: x4 = %0d, expected 84",
                     dut.id_unit.regfile_inst.regs[4]);
            $finish;
        end

        $display("PASS: x1 = 100");
        $display("PASS: x2 = 42");
        $display("PASS: x3 = 42");
        $display("PASS: x4 = 84");

        $display("");
        $display("========================================");
        $display("ALL LOAD/STORE + HAZARD TESTS PASSED");
        $display("========================================");

        $finish;
    end

    // Show only actual register writebacks.
    always @(posedge clk) begin
        if (debug_wb_we && (debug_wb_rd != 5'd0)) begin
            $display(
                "WB: x%0d = %0d",
                debug_wb_rd,
                debug_wb_data
            );
        end
    end

endmodule
