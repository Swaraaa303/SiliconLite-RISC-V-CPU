module riscv_core (
    input  logic clk,
    input  logic reset,

    output logic [31:0] debug_pc,
    output logic [31:0] debug_wb_data,
    output logic [4:0]  debug_wb_rd,
    output logic        debug_wb_we
);

    // ---------------------------------------------------------
    // IF stage
    // ---------------------------------------------------------

    logic [31:0] pc;
    logic [31:0] instr;
    logic [31:0] next_pc;

    logic branch_taken;
    logic [31:0] branch_target;
    logic branch_flush;

    logic stall;

    // Branches are resolved in EX. Use the resolved branch
    // decision to squash younger instructions in the pipeline.
    assign branch_flush = branch_taken;

    if_stage if_unit (
        .clk           (clk),
        .reset         (reset),
        .stall         (stall),
        .flush         (branch_flush),
        .branch_taken  (branch_taken),
        .branch_target (branch_target),
        .pc            (pc),
        .instr         (instr),
        .next_pc       (next_pc)
    );

    assign debug_pc = pc;

    // ---------------------------------------------------------
    // IF/ID signals
    // ---------------------------------------------------------

    logic [31:0] id_pc;
    logic [31:0] id_instr;

    // ---------------------------------------------------------
    // ID stage
    // ---------------------------------------------------------

    logic [4:0] id_rs1;
    logic [4:0] id_rs2;
    logic [4:0] id_rd;

    logic [31:0] id_rs1_data;
    logic [31:0] id_rs2_data;
    logic [31:0] id_imm;

    logic [3:0] id_alu_ctrl;
    logic id_alu_src;
    logic id_reg_write;
    logic id_mem_read;
    logic id_mem_write;
    logic id_mem_to_reg;
    logic id_branch;
    logic id_branch_ne;

    logic [31:0] wb_data;

    id_stage id_unit (
        .clk        (clk),
        .reset      (reset),
        .pc         (id_pc),
        .instr      (id_instr),

        .wb_we      (debug_wb_we),
        .wb_rd      (debug_wb_rd),
        .wb_data    (wb_data),

        .rs1        (id_rs1),
        .rs2        (id_rs2),
        .rd         (id_rd),
        .rs1_data   (id_rs1_data),
        .rs2_data   (id_rs2_data),
        .imm        (id_imm),

        .alu_ctrl   (id_alu_ctrl),
        .alu_src    (id_alu_src),
        .reg_write  (id_reg_write),
        .mem_read   (id_mem_read),
        .mem_write  (id_mem_write),
        .mem_to_reg (id_mem_to_reg),
        .branch     (id_branch),
        .branch_ne  (id_branch_ne)
    );

    // ---------------------------------------------------------
    // ID/EX signals
    // ---------------------------------------------------------

    logic [31:0] ex_rs1_data;
    logic [31:0] ex_rs2_data;
    logic [31:0] ex_imm;
    logic [4:0] ex_rs1;
    logic [4:0] ex_rs2;
    logic [4:0] ex_rd;
    logic [31:0] ex_pc;

    logic [3:0] ex_alu_ctrl;
    logic ex_alu_src;
    logic ex_reg_write;
    logic ex_mem_read;
    logic ex_mem_write;
    logic ex_mem_to_reg;
    logic ex_branch;
    logic ex_branch_ne;

    // ---------------------------------------------------------
    // Hazard unit
    // ---------------------------------------------------------

    logic [1:0] forward_a;
    logic [1:0] forward_b;

    logic [4:0] mem_rd;
    logic mem_reg_write;

    logic [4:0] wb_rd;
    logic wb_reg_write;

    hazard_unit hazard (
        .id_ex_rs1       (ex_rs1),
        .id_ex_rs2       (ex_rs2),

        .ex_mem_rd       (mem_rd),
        .ex_mem_reg_write(mem_reg_write),

        .mem_wb_rd       (wb_rd),
        .mem_wb_reg_write(wb_reg_write),

        .if_id_rs1       (id_rs1),
        .if_id_rs2       (id_rs2),

        .id_ex_rd        (ex_rd),
        .id_ex_mem_read  (ex_mem_read),

        .forward_a       (forward_a),
        .forward_b       (forward_b),
        .stall           (stall)
    );

    // ---------------------------------------------------------
    // Pipeline control
    // ---------------------------------------------------------

    logic id_ex_bubble;

    assign id_ex_bubble = stall;

    // ---------------------------------------------------------
    // EX stage
    // ---------------------------------------------------------

    logic [31:0] ex_alu_result;
    logic [31:0] ex_store_data;
    logic ex_zero;

    ex_stage ex_unit (
        .rs1_data      (ex_rs1_data),
        .rs2_data      (ex_rs2_data),
        .imm           (ex_imm),
        .pc            (ex_pc),

        .alu_ctrl      (ex_alu_ctrl),
        .alu_src       (ex_alu_src),

        .forward_a     (forward_a),
        .forward_b     (forward_b),

        .ex_mem_result (mem_alu_result),
        .mem_wb_result (wb_data),

        .branch        (ex_branch),
        .branch_ne     (ex_branch_ne),

        .alu_result    (ex_alu_result),
        .store_data    (ex_store_data),
        .branch_taken  (branch_taken),
        .branch_target (branch_target),
        .zero          (ex_zero)
    );

    // ---------------------------------------------------------
    // EX/MEM control
    // ---------------------------------------------------------

    logic [31:0] mem_alu_result;
    logic [31:0] mem_store_data;

    logic mem_mem_read;
    logic mem_mem_write;
    logic mem_mem_to_reg;

    // ---------------------------------------------------------
    // MEM stage
    // ---------------------------------------------------------

    logic [31:0] mem_read_data;

    mem_stage mem_unit (
        .clk        (clk),
        .alu_result (mem_alu_result),
        .store_data (mem_store_data),
        .mem_read   (mem_mem_read),
        .mem_write  (mem_mem_write),
        .read_data  (mem_read_data)
    );

    // ---------------------------------------------------------
    // MEM/WB signals
    // ---------------------------------------------------------

    logic [31:0] wb_read_data;
    logic [31:0] wb_alu_result;
    logic        wb_mem_to_reg;

    // ---------------------------------------------------------
    // WB stage
    // ---------------------------------------------------------

    wb_stage wb_unit (
        .alu_result (wb_alu_result),
        .mem_data   (wb_read_data),
        .mem_to_reg (wb_mem_to_reg),
        .wb_data    (wb_data)
    );

    assign debug_wb_data = wb_data;
    assign debug_wb_rd   = wb_rd;
    assign debug_wb_we   = wb_reg_write;

    // ---------------------------------------------------------
    // Pipeline registers
    // ---------------------------------------------------------

    pipeline_registers pipe (
        .clk          (clk),
        .reset        (reset),

        // IF/ID
        .if_pc        (pc),
        .if_instr     (instr),
        .if_stall     (stall),
        .if_flush     (branch_flush),

        .id_pc        (id_pc),
        .id_instr     (id_instr),

        // ID/EX
        .id_rs1_data  (id_rs1_data),
        .id_rs2_data  (id_rs2_data),
        .id_imm       (id_imm),
        .id_rs1       (id_rs1),
        .id_rs2       (id_rs2),
        .id_rd        (id_rd),
        .id_pc_in     (id_pc),
        .id_alu_ctrl  (id_alu_ctrl),
        .id_alu_src   (id_alu_src),
        .id_reg_write (id_reg_write),
        .id_mem_read  (id_mem_read),
        .id_mem_write (id_mem_write),
        .id_mem_to_reg(id_mem_to_reg),
        .id_branch    (id_branch),
        .id_branch_ne (id_branch_ne),

        .id_ex_bubble (id_ex_bubble),
        .id_ex_flush  (branch_flush),

        .ex_rs1_data  (ex_rs1_data),
        .ex_rs2_data  (ex_rs2_data),
        .ex_imm       (ex_imm),
        .ex_rs1       (ex_rs1),
        .ex_rs2       (ex_rs2),
        .ex_rd        (ex_rd),
        .ex_pc        (ex_pc),
        .ex_alu_ctrl  (ex_alu_ctrl),
        .ex_alu_src   (ex_alu_src),
        .ex_reg_write (ex_reg_write),
        .ex_mem_read  (ex_mem_read),
        .ex_mem_write (ex_mem_write),
        .ex_mem_to_reg(ex_mem_to_reg),
        .ex_branch    (ex_branch),
        .ex_branch_ne (ex_branch_ne),

        // EX/MEM
        .ex_alu_result   (ex_alu_result),
        .ex_store_data   (ex_store_data),
        .ex_rd_in        (ex_rd),
        .ex_reg_write_in (ex_reg_write),
        .ex_mem_read_in  (ex_mem_read),
        .ex_mem_write_in (ex_mem_write),
        .ex_mem_to_reg_in(ex_mem_to_reg),

        .mem_alu_result  (mem_alu_result),
        .mem_store_data  (mem_store_data),
        .mem_rd          (mem_rd),
        .mem_reg_write   (mem_reg_write),
        .mem_mem_read    (mem_mem_read),
        .mem_mem_write   (mem_mem_write),
        .mem_mem_to_reg  (mem_mem_to_reg),

        // MEM/WB
        .mem_read_data_in  (mem_read_data),
        .mem_alu_result_in (mem_alu_result),
        .mem_rd_in         (mem_rd),
        .mem_reg_write_in  (mem_reg_write),
        .mem_mem_to_reg_in (mem_mem_to_reg),

        .wb_read_data   (wb_read_data),
        .wb_alu_result  (wb_alu_result),
        .wb_rd          (wb_rd),
        .wb_reg_write   (wb_reg_write),
        .wb_mem_to_reg  (wb_mem_to_reg)
    );

endmodule
