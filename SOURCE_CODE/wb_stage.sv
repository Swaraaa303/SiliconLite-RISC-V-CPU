module wb_stage (
    input  logic [31:0] alu_result,
    input  logic [31:0] mem_data,
    input  logic        mem_to_reg,

    output logic [31:0] wb_data
);

    always_comb begin
        if (mem_to_reg)
            wb_data = mem_data;
        else
            wb_data = alu_result;
    end

endmodule
