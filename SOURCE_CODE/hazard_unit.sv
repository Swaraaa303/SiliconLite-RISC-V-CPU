module hazard_unit (
    // ID/EX source registers
    input logic [4:0] id_ex_rs1,
    input logic [4:0] id_ex_rs2,

    // EX/MEM destination
    input logic [4:0] ex_mem_rd,
    input logic       ex_mem_reg_write,

    // MEM/WB destination
    input logic [4:0] mem_wb_rd,
    input logic       mem_wb_reg_write,

    // Load-use hazard detection
    input logic [4:0] if_id_rs1,
    input logic [4:0] if_id_rs2,
    input logic [4:0] id_ex_rd,
    input logic       id_ex_mem_read,

    output logic [1:0] forward_a,
    output logic [1:0] forward_b,
    output logic       stall
);

    always_comb begin
        // No forwarding by default
        forward_a = 2'b00;
        forward_b = 2'b00;

        // EX/MEM forwarding has priority
        if (ex_mem_reg_write &&
            (ex_mem_rd != 5'd0) &&
            (ex_mem_rd == id_ex_rs1))
            forward_a = 2'b10;

        else if (mem_wb_reg_write &&
                 (mem_wb_rd != 5'd0) &&
                 (mem_wb_rd == id_ex_rs1))
            forward_a = 2'b01;

        if (ex_mem_reg_write &&
            (ex_mem_rd != 5'd0) &&
            (ex_mem_rd == id_ex_rs2))
            forward_b = 2'b10;

        else if (mem_wb_reg_write &&
                 (mem_wb_rd != 5'd0) &&
                 (mem_wb_rd == id_ex_rs2))
            forward_b = 2'b01;

        // Load-use hazard: insert one stall
        stall = 1'b0;

        if (id_ex_mem_read &&
            (id_ex_rd != 5'd0) &&
            ((id_ex_rd == if_id_rs1) ||
             (id_ex_rd == if_id_rs2)))
            stall = 1'b1;
    end

endmodule
