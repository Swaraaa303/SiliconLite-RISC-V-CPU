module pipeline_registers (
    input logic clk,
    input logic reset,

    // IF/ID
    input  logic [31:0] if_pc,
    input  logic [31:0] if_instr,
    input  logic        if_stall,
    input  logic        if_flush,

    output logic [31:0] id_pc,
    output logic [31:0] id_instr,

    // ID/EX
    input  logic [31:0] id_rs1_data,
    input  logic [31:0] id_rs2_data,
    input  logic [31:0] id_imm,
    input  logic [4:0]  id_rs1,
    input  logic [4:0]  id_rs2,
    input  logic [4:0]  id_rd,
    input  logic [31:0] id_pc_in,
    input  logic [3:0]  id_alu_ctrl,
    input  logic        id_alu_src,
    input  logic        id_reg_write,
    input  logic        id_mem_read,
    input  logic        id_mem_write,
    input  logic        id_mem_to_reg,
    input  logic        id_branch,
    input  logic        id_branch_ne,

    // Bubble control for load-use hazard
    input  logic        id_ex_bubble,
    input  logic        id_ex_flush,

    output logic [31:0] ex_rs1_data,
    output logic [31:0] ex_rs2_data,
    output logic [31:0] ex_imm,
    output logic [4:0]  ex_rs1,
    output logic [4:0]  ex_rs2,
    output logic [4:0]  ex_rd,
    output logic [31:0] ex_pc,
    output logic [3:0]  ex_alu_ctrl,
    output logic        ex_alu_src,
    output logic        ex_reg_write,
    output logic        ex_mem_read,
    output logic        ex_mem_write,
    output logic        ex_mem_to_reg,
    output logic        ex_branch,
    output logic        ex_branch_ne,

    // EX/MEM
    input  logic [31:0] ex_alu_result,
    input  logic [31:0] ex_store_data,
    input  logic [4:0]  ex_rd_in,
    input  logic        ex_reg_write_in,
    input  logic        ex_mem_read_in,
    input  logic        ex_mem_write_in,
    input  logic        ex_mem_to_reg_in,

    output logic [31:0] mem_alu_result,
    output logic [31:0] mem_store_data,
    output logic [4:0]  mem_rd,
    output logic        mem_reg_write,
    output logic        mem_mem_read,
    output logic        mem_mem_write,
    output logic        mem_mem_to_reg,

    // MEM/WB
    input  logic [31:0] mem_read_data_in,
    input  logic [31:0] mem_alu_result_in,
    input  logic [4:0]  mem_rd_in,
    input  logic        mem_reg_write_in,
    input  logic        mem_mem_to_reg_in,

    output logic [31:0] wb_read_data,
    output logic [31:0] wb_alu_result,
    output logic [4:0]  wb_rd,
    output logic        wb_reg_write,
    output logic        wb_mem_to_reg
);

    always_ff @(posedge clk) begin
        if (reset) begin

            // IF/ID
            id_pc <= 32'd0;
            id_instr <= 32'h00000013;

            // ID/EX
            ex_rs1_data <= 32'd0;
            ex_rs2_data <= 32'd0;
            ex_imm <= 32'd0;
            ex_rs1 <= 5'd0;
            ex_rs2 <= 5'd0;
            ex_rd <= 5'd0;
            ex_pc <= 32'd0;
            ex_alu_ctrl <= 4'd0;
            ex_alu_src <= 1'b0;
            ex_reg_write <= 1'b0;
            ex_mem_read <= 1'b0;
            ex_mem_write <= 1'b0;
            ex_mem_to_reg <= 1'b0;
            ex_branch <= 1'b0;
            ex_branch_ne <= 1'b0;

            // EX/MEM
            mem_alu_result <= 32'd0;
            mem_store_data <= 32'd0;
            mem_rd <= 5'd0;
            mem_reg_write <= 1'b0;
            mem_mem_read <= 1'b0;
            mem_mem_write <= 1'b0;
            mem_mem_to_reg <= 1'b0;

            // MEM/WB
            wb_read_data <= 32'd0;
            wb_alu_result <= 32'd0;
            wb_rd <= 5'd0;
            wb_reg_write <= 1'b0;
            wb_mem_to_reg <= 1'b0;

        end
        else begin

            // -------------------------------------------------
            // IF/ID
            // -------------------------------------------------
            if (if_flush) begin
                id_pc <= 32'd0;
                id_instr <= 32'h00000013;
            end
            else if (!if_stall) begin
                id_pc <= if_pc;
                id_instr <= if_instr;
            end

            // -------------------------------------------------
            // ID/EX
            // -------------------------------------------------
            // On a load-use hazard, insert a NOP/bubble.
            if (id_ex_flush || id_ex_bubble) begin
                ex_rs1_data <= 32'd0;
                ex_rs2_data <= 32'd0;
                ex_imm <= 32'd0;
                ex_rs1 <= 5'd0;
                ex_rs2 <= 5'd0;
                ex_rd <= 5'd0;
                ex_pc <= 32'd0;
                ex_alu_ctrl <= 4'd0;
                ex_alu_src <= 1'b0;
                ex_reg_write <= 1'b0;
                ex_mem_read <= 1'b0;
                ex_mem_write <= 1'b0;
                ex_mem_to_reg <= 1'b0;
                ex_branch <= 1'b0;
                ex_branch_ne <= 1'b0;
            end
            else begin
                ex_rs1_data <= id_rs1_data;
                ex_rs2_data <= id_rs2_data;
                ex_imm <= id_imm;
                ex_rs1 <= id_rs1;
                ex_rs2 <= id_rs2;
                ex_rd <= id_rd;
                ex_pc <= id_pc_in;
                ex_alu_ctrl <= id_alu_ctrl;
                ex_alu_src <= id_alu_src;
                ex_reg_write <= id_reg_write;
                ex_mem_read <= id_mem_read;
                ex_mem_write <= id_mem_write;
                ex_mem_to_reg <= id_mem_to_reg;
                ex_branch <= id_branch;
                ex_branch_ne <= id_branch_ne;
            end

            // -------------------------------------------------
            // EX/MEM
            // -------------------------------------------------
            mem_alu_result <= ex_alu_result;
            mem_store_data <= ex_store_data;
            mem_rd <= ex_rd_in;
            mem_reg_write <= ex_reg_write_in;
            mem_mem_read <= ex_mem_read_in;
            mem_mem_write <= ex_mem_write_in;
            mem_mem_to_reg <= ex_mem_to_reg_in;

            // -------------------------------------------------
            // MEM/WB
            // -------------------------------------------------
            wb_read_data <= mem_read_data_in;
            wb_alu_result <= mem_alu_result_in;
            wb_rd <= mem_rd_in;
            wb_reg_write <= mem_reg_write_in;
            wb_mem_to_reg <= mem_mem_to_reg_in;

        end
    end

endmodule
