module id_stage (
    input  logic        clk,
    input  logic        reset,
    input  logic [31:0] pc,
    input  logic [31:0] instr,

    // Write-back interface
    input  logic        wb_we,
    input  logic [4:0]  wb_rd,
    input  logic [31:0] wb_data,

    output logic [4:0]  rs1,
    output logic [4:0]  rs2,
    output logic [4:0]  rd,
    output logic [31:0] rs1_data,
    output logic [31:0] rs2_data,
    output logic [31:0] imm,

    output logic [3:0]  alu_ctrl,
    output logic        alu_src,
    output logic        reg_write,
    output logic        mem_read,
    output logic        mem_write,
    output logic        mem_to_reg,
    output logic        branch,
    output logic        branch_ne
);

    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];
    assign rd  = instr[11:7];

    regfile regfile_inst (
        .clk   (clk),
        .reset (reset),
        .we    (wb_we),
        .rs1   (rs1),
        .rs2   (rs2),
        .rd    (wb_rd),
        .wd    (wb_data),
        .rd1   (rs1_data),
        .rd2   (rs2_data)
    );

    imm_gen immediate_generator (
        .instr (instr),
        .imm   (imm)
    );

    control_unit control (
        .opcode     (instr[6:0]),
        .funct3     (instr[14:12]),
        .funct7     (instr[31:25]),
        .reg_write  (reg_write),
        .alu_src    (alu_src),
        .mem_read   (mem_read),
        .mem_write  (mem_write),
        .mem_to_reg (mem_to_reg),
        .branch     (branch),
        .branch_ne  (branch_ne),
        .alu_ctrl   (alu_ctrl)
    );

endmodule
