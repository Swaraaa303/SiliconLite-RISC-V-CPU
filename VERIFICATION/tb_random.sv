`timescale 1ns/1ps

module tb_random;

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

    // ---------------------------------------------------------
    // Clock
    // ---------------------------------------------------------
    initial clk = 1'b0;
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

    function automatic [31:0] rtype(
        input [4:0] rd,
        input [4:0] rs1,
        input [4:0] rs2,
        input [2:0] funct3,
        input [6:0] funct7
    );
        rtype = {funct7, rs2, rs1, funct3, rd, 7'b0110011};
    endfunction

    // ---------------------------------------------------------
    // Reference model
    // ---------------------------------------------------------

    logic [31:0] ref_regs [0:31];
    integer i;
    integer j;
    integer errors;

    integer rd_rand;
    integer rs1_rand;
    integer rs2_rand;
    integer imm_rand;
    integer op_rand;

    // Functional coverage counters
    integer cov_addi;
    integer cov_add;
    integer cov_sub;
    integer cov_and;
    integer cov_or;

    reg [31:0] program_mem [0:31];

    // ---------------------------------------------------------
    // Main test
    // ---------------------------------------------------------

    initial begin
        errors = 0;

        cov_addi = 0;
        cov_add  = 0;
        cov_sub  = 0;
        cov_and  = 0;
        cov_or   = 0;

        // Reset reference model
        for (i = 0; i < 32; i = i + 1)
            ref_regs[i] = 0;

        // Clear instruction memory
        for (i = 0; i < 256; i = i + 1)
            dut.if_unit.imem.mem[i] = 32'h00000013;

        // -----------------------------------------------------
        // Generate a controlled random program
        // -----------------------------------------------------

        for (i = 0; i < 32; i = i + 1) begin

            rd_rand  = $urandom_range(1, 7);
            rs1_rand = $urandom_range(0, 7);
            rs2_rand = $urandom_range(0, 7);
            imm_rand = $urandom_range(20) - 10;
            op_rand  = $urandom_range(0, 4);

            case (op_rand)

                0: begin
                    cov_addi = cov_addi + 1;
                    program_mem[i] = addi(rd_rand, rs1_rand, imm_rand);
                    ref_regs[rd_rand] =
                        ref_regs[rs1_rand] + imm_rand;
                end

                1: begin
                    cov_add = cov_add + 1;
                    program_mem[i] =
                        rtype(rd_rand, rs1_rand, rs2_rand,
                              3'b000, 7'b0000000);
                    ref_regs[rd_rand] =
                        ref_regs[rs1_rand] + ref_regs[rs2_rand];
                end

                2: begin
                    cov_sub = cov_sub + 1;
                    program_mem[i] =
                        rtype(rd_rand, rs1_rand, rs2_rand,
                              3'b000, 7'b0100000);
                    ref_regs[rd_rand] =
                        ref_regs[rs1_rand] - ref_regs[rs2_rand];
                end

                3: begin
                    cov_and = cov_and + 1;
                    program_mem[i] =
                        rtype(rd_rand, rs1_rand, rs2_rand,
                              3'b111, 7'b0000000);
                    ref_regs[rd_rand] =
                        ref_regs[rs1_rand] & ref_regs[rs2_rand];
                end

                default: begin
                    cov_or = cov_or + 1;
                    program_mem[i] =
                        rtype(rd_rand, rs1_rand, rs2_rand,
                              3'b110, 7'b0000000);
                    ref_regs[rd_rand] =
                        ref_regs[rs1_rand] | ref_regs[rs2_rand];
                end

            endcase

            // x0 is always zero
            ref_regs[0] = 0;

            dut.if_unit.imem.mem[i] = program_mem[i];

            $display("RAND[%0d] = %08h  rd=x%0d rs1=x%0d rs2=x%0d op=%0d",
                     i, program_mem[i], rd_rand, rs1_rand, rs2_rand, op_rand);
        end

        // -----------------------------------------------------
        // Reset CPU
        // -----------------------------------------------------

        reset = 1'b1;

        #12;

        reset = 1'b0;

        // Allow pipeline to execute and drain
        #400;

        // -----------------------------------------------------
        // Compare CPU register file with reference model
        // -----------------------------------------------------

        $display("");
        $display("========================================");
        $display("RANDOMIZED INSTRUCTION TEST");
        $display("========================================");

        for (j = 0; j < 8; j = j + 1) begin

            if (dut.id_unit.regfile_inst.regs[j] !==
                ref_regs[j]) begin

                $display(
                    "FAIL: x%0d CPU=%0d REF=%0d",
                    j,
                    $signed(dut.id_unit.regfile_inst.regs[j]),
                    ref_regs[j]
                );

                errors = errors + 1;
            end
            else begin

                $display(
                    "PASS: x%0d = %0d",
                    j,
                    $signed(dut.id_unit.regfile_inst.regs[j])
                );

            end
        end

        $display("");
        $display("========================================");
        $display("FUNCTIONAL COVERAGE SUMMARY");
        $display("========================================");
        $display("ADDI : %0d", cov_addi);
        $display("ADD  : %0d", cov_add);
        $display("SUB  : %0d", cov_sub);
        $display("AND  : %0d", cov_and);
        $display("OR   : %0d", cov_or);

        if (cov_addi > 0 &&
            cov_add  > 0 &&
            cov_sub  > 0 &&
            cov_and  > 0 &&
            cov_or   > 0)
            $display("INSTRUCTION COVERAGE: 100%%");
        else
            $display("INSTRUCTION COVERAGE: INCOMPLETE");

        $display("========================================");

        if (errors == 0)
            $display("RANDOMIZED TEST PASSED");
        else
            $display("RANDOMIZED TEST FAILED: %0d errors", errors);

        $display("========================================");

        $finish;
    end

endmodule
