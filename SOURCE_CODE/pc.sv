module program_counter (
    input  logic        clk,
    input  logic        reset,
    input  logic [31:0] next_pc,
    output logic [31:0] pc
);

    always_ff @(posedge clk) begin
        if (reset)
            pc <= 32'd0;
        else
            pc <= next_pc;
    end

endmodule


module next_pc_logic (
    input  logic [31:0] pc,
    input  logic        branch_taken,
    input  logic [31:0] branch_target,
    output logic [31:0] next_pc
);

    always_comb begin
        if (branch_taken)
            next_pc = branch_target;
        else
            next_pc = pc + 32'd4;
    end

endmodule
