module ex_stage (
    input  logic [31:0] rs1_data,
    input  logic [31:0] rs2_data,
    input  logic [31:0] imm,
    input  logic [31:0] pc,

    input  logic [3:0] alu_ctrl,
    input  logic       alu_src,

    // Forwarding controls
    input  logic [1:0] forward_a,
    input  logic [1:0] forward_b,

    input  logic [31:0] ex_mem_result,
    input  logic [31:0] mem_wb_result,

    input  logic branch,
    input  logic branch_ne,

    output logic [31:0] alu_result,
    output logic [31:0] store_data,
    output logic        branch_taken,
    output logic [31:0] branch_target,
    output logic        zero
);

    logic [31:0] operand_a;
    logic [31:0] operand_b_reg;
    logic [31:0] operand_b;

    always_comb begin
        case (forward_a)
            2'b00: operand_a = rs1_data;
            2'b01: operand_a = mem_wb_result;
            2'b10: operand_a = ex_mem_result;
            default: operand_a = rs1_data;
        endcase

        case (forward_b)
            2'b00: operand_b_reg = rs2_data;
            2'b01: operand_b_reg = mem_wb_result;
            2'b10: operand_b_reg = ex_mem_result;
            default: operand_b_reg = rs2_data;
        endcase
    end

    assign store_data = operand_b_reg;

    assign operand_b = alu_src ? imm : operand_b_reg;

    alu alu_unit (
        .a        (operand_a),
        .b        (operand_b),
        .alu_ctrl (alu_ctrl),
        .result   (alu_result),
        .zero     (zero)
    );

    assign branch_target = pc + imm;

    always_comb begin
        branch_taken = 1'b0;

        if (branch) begin
            if (!branch_ne && zero)
                branch_taken = 1'b1;
            else if (branch_ne && !zero)
                branch_taken = 1'b1;
        end
    end

endmodule
