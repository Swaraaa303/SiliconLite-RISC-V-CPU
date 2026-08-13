module tb_riscv_core;

    logic clk;
    logic reset;

    logic [31:0] debug_pc;
    logic [31:0] debug_wb_data;
    logic [4:0]  debug_wb_rd;
    logic        debug_wb_we;

    riscv_core dut (
        .clk          (clk),
        .reset        (reset),
        .debug_pc     (debug_pc),
        .debug_wb_data(debug_wb_data),
        .debug_wb_rd  (debug_wb_rd),
        .debug_wb_we  (debug_wb_we)
    );

    always #5 clk = ~clk;

    // RISC-V instruction encoders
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

    integer i;
    integer wb_count;

    initial begin
        clk = 1'b0;
        reset = 1'b1;
        wb_count = 0;

        // ----------------------------------------------------
        // Load test program into instruction memory
        // ----------------------------------------------------

        // ADDI x1, x0, 10
        dut.if_unit.imem.mem[0] = addi(5'd1, 5'd0, 10);

        // ADDI x2, x0, 20
        dut.if_unit.imem.mem[1] = addi(5'd2, 5'd0, 20);

        // ADD x3, x1, x2
        dut.if_unit.imem.mem[2] =
            rtype(5'd3, 5'd1, 5'd2, 3'b000, 7'b0000000);

        // SUB x4, x2, x1
        dut.if_unit.imem.mem[3] =
            rtype(5'd4, 5'd2, 5'd1, 3'b000, 7'b0100000);

        // AND x5, x1, x2
        dut.if_unit.imem.mem[4] =
            rtype(5'd5, 5'd1, 5'd2, 3'b111, 7'b0000000);

        // OR x6, x1, x2
        dut.if_unit.imem.mem[5] =
            rtype(5'd6, 5'd1, 5'd2, 3'b110, 7'b0000000);

        // XOR x7, x1, x2
        dut.if_unit.imem.mem[6] =
            rtype(5'd7, 5'd1, 5'd2, 3'b100, 7'b0000000);

        // Remaining locations = NOP
        for (i = 7; i < 256; i = i + 1)
            dut.if_unit.imem.mem[i] = 32'h00000013;

        // Hold reset for a couple of cycles
        #12;
        reset = 1'b0;

        // Run long enough for the pipeline to drain
        #180;

        $display("");
        $display("========================================");
        $display("RISC-V CPU FUNCTIONAL TEST COMPLETE");
        $display("========================================");

        $finish;
    end

    always @(posedge clk) begin

        $display(
            "DBG PC=%08h | EX rs1=x%0d rs2=x%0d | fA=%b fB=%b | EX/MEM rd=x%0d we=%b | MEM/WB rd=x%0d we=%b",
            debug_pc,
            dut.ex_rs1,
            dut.ex_rs2,
            dut.forward_a,
            dut.forward_b,
            dut.mem_rd,
            dut.mem_reg_write,
            dut.wb_rd,
            dut.wb_reg_write
        );

        if (debug_wb_we) begin
            wb_count = wb_count + 1;

            $display(
                "WB: rd=x%0d data=%0d (0x%08h) PC=0x%08h",
                debug_wb_rd,
                debug_wb_data,
                debug_wb_data,
                debug_pc
            );
        end
    end

endmodule
