module if_stage (
    input  logic        clk,
    input  logic        reset,
    input  logic        stall,
    input  logic        flush,
    input  logic        branch_taken,
    input  logic [31:0] branch_target,

    output logic [31:0] pc,
    output logic [31:0] instr,
    output logic [31:0] next_pc
);

    logic [31:0] pc_next;

    program_counter pc_unit (
        .clk     (clk),
        .reset   (reset),
        .next_pc (pc_next),
        .pc      (pc)
    );

    instr_mem imem (
        .addr  (pc),
        .instr (instr)
    );

    next_pc_logic npc_unit (
        .pc            (pc),
        .branch_taken  (branch_taken),
        .branch_target (branch_target),
        .next_pc       (next_pc)
    );

    always_comb begin
        pc_next = next_pc;

        if (stall)
            pc_next = pc;
    end

endmodule
