module pipeline_regs (
    input logic clk,
    input logic reset,
    input logic stall,
    input logic flush,

    input logic [31:0] if_pc,
    input logic [31:0] if_instr,

    output logic [31:0] id_pc,
    output logic [31:0] id_instr
);

    always_ff @(posedge clk) begin
        if (reset) begin
            id_pc    <= 32'd0;
            id_instr <= 32'h00000013; // RISC-V NOP: ADDI x0,x0,0
        end
        else if (flush) begin
            id_pc    <= 32'd0;
            id_instr <= 32'h00000013;
        end
        else if (!stall) begin
            id_pc    <= if_pc;
            id_instr <= if_instr;
        end
    end

endmodule
