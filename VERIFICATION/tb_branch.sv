module tb_branch;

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
    // Instruction encoders
    // ---------------------------------------------------------

    function automatic [31:0] addi(
        input [4:0] rd,
        input [4:0] rs1,
        input integer imm
    );
        addi = {imm[11:0], rs1, 3'b000, rd, 7'b0010011};
    endfunction

    // B-type BEQ/BNE encoder.
    // imm must be a signed branch offset in bytes.
    function automatic [31:0] branch_inst(
        input [4:0] rs1,
        input [4:0] rs2,
        input integer imm,
        input logic bne
    );
        reg [12:0] bimm;
        reg [31:0] inst;
        begin
            bimm = imm;

            inst = 32'd0;

            inst[31]    = bimm[12];
            inst[30:25] = bimm[10:5];
            inst[24:20] = rs2;
            inst[19:15] = rs1;
            inst[14:12] = bne ? 3'b001 : 3'b000;
            inst[11:8]  = bimm[4:1];
            inst[7]     = bimm[11];
            inst[6:0]   = 7'b1100011;

            branch_inst = inst;
        end
    endfunction

    integer i;

    initial begin
        $dumpfile("sim/branch_wave.vcd");
        $dumpvars(0, tb_branch.dut);

        clk   = 1'b0;
        reset = 1'b1;

        // -----------------------------------------------------
        // TEST PROGRAM
        //
        // 0: ADDI x1, x0, 10
        // 1: ADDI x2, x0, 10
        // 2: BEQ  x1, x2, +12
        // 3: ADDI x3, x0, 99    <-- MUST BE FLUSHED
        // 4: ADDI x3, x0, 88    <-- MUST BE FLUSHED
        // 5: ADDI x4, x0, 42    <-- TARGET
        //
        // Then:
        //
        // 6: ADDI x5, x0, 7
        // 7: BNE  x5, x5, +8   <-- NOT TAKEN
        // 8: ADDI x6, x0, 55   <-- MUST EXECUTE
        // 9: ADDI x7, x0, 66
        // -----------------------------------------------------

        dut.if_unit.imem.mem[0] =
            addi(5'd1, 5'd0, 10);

        dut.if_unit.imem.mem[1] =
            addi(5'd2, 5'd0, 10);

        // PC = 8, target = 20 => offset = 12
        dut.if_unit.imem.mem[2] =
            branch_inst(5'd1, 5'd2, 12, 1'b0);

        // These two instructions must NOT commit.
        dut.if_unit.imem.mem[3] =
            addi(5'd3, 5'd0, 99);

        dut.if_unit.imem.mem[4] =
            addi(5'd3, 5'd0, 88);

        // Branch target: PC = 20
        dut.if_unit.imem.mem[5] =
            addi(5'd4, 5'd0, 42);

        // BNE not-taken test
        dut.if_unit.imem.mem[6] =
            addi(5'd5, 5'd0, 7);

        // PC = 28, target = 36, but x5 == x5,
        // so BNE must NOT be taken.
        dut.if_unit.imem.mem[7] =
            branch_inst(5'd5, 5'd5, 8, 1'b1);

        dut.if_unit.imem.mem[8] =
            addi(5'd6, 5'd0, 55);

        dut.if_unit.imem.mem[9] =
            addi(5'd7, 5'd0, 66);

        // Remaining memory = NOP
        for (i = 10; i < 256; i = i + 1)
            dut.if_unit.imem.mem[i] = 32'h00000013;

        // Release reset
        #12;
        reset = 1'b0;

        // Let pipeline execute and drain.
        #260;

        $display("");
        $display("========================================");
        $display("BRANCH / PIPELINE FLUSH TEST");
        $display("========================================");

        // -----------------------------------------------------
        // BEQ checks
        // -----------------------------------------------------

        if (dut.id_unit.regfile_inst.regs[1] !== 32'd10) begin
            $display("FAIL: x1 = %0d, expected 10",
                     dut.id_unit.regfile_inst.regs[1]);
            $finish;
        end

        if (dut.id_unit.regfile_inst.regs[2] !== 32'd10) begin
            $display("FAIL: x2 = %0d, expected 10",
                     dut.id_unit.regfile_inst.regs[2]);
            $finish;
        end

        if (dut.id_unit.regfile_inst.regs[3] !== 32'd0) begin
            $display(
                "FAIL: x3 = %0d, expected 0 (flushed instructions executed!)",
                dut.id_unit.regfile_inst.regs[3]
            );
            $finish;
        end

        if (dut.id_unit.regfile_inst.regs[4] !== 32'd42) begin
            $display("FAIL: x4 = %0d, expected 42",
                     dut.id_unit.regfile_inst.regs[4]);
            $finish;
        end

        $display("PASS: BEQ taken and wrong-path instructions flushed");
        $display("PASS: x4 reached branch target with value 42");

        // -----------------------------------------------------
        // BNE not-taken checks
        // -----------------------------------------------------

        if (dut.id_unit.regfile_inst.regs[5] !== 32'd7) begin
            $display("FAIL: x5 = %0d, expected 7",
                     dut.id_unit.regfile_inst.regs[5]);
            $finish;
        end

        if (dut.id_unit.regfile_inst.regs[6] !== 32'd55) begin
            $display(
                "FAIL: x6 = %0d, expected 55 (BNE incorrectly taken)",
                dut.id_unit.regfile_inst.regs[6]
            );
            $finish;
        end

        if (dut.id_unit.regfile_inst.regs[7] !== 32'd66) begin
            $display("FAIL: x7 = %0d, expected 66",
                     dut.id_unit.regfile_inst.regs[7]);
            $finish;
        end

        $display("PASS: BNE not taken correctly");
        $display("PASS: sequential instructions continued");

        $display("");
        $display("========================================");
        $display("ALL BRANCH / FLUSH TESTS PASSED");
        $display("========================================");

        $finish;
    end

    // Debug pipeline timing.
    always @(posedge clk) begin
        $display(
            "DBG t=%0t PC=%08h branch=%b target=%08h | IFID=%08h | IDEX_branch=%b IDEX_rd=x%0d",
            $time,
            debug_pc,
            dut.branch_taken,
            dut.branch_target,
            dut.id_instr,
            dut.ex_branch,
            dut.ex_rd
        );

        if (debug_wb_we && (debug_wb_rd != 5'd0))
            $display(
                "WB: x%0d = %0d",
                debug_wb_rd,
                debug_wb_data
            );
    end

endmodule
