module regfile (
    input  logic        clk,
    input  logic        reset,
    input  logic        we,
    input  logic [4:0]  rs1,
    input  logic [4:0]  rs2,
    input  logic [4:0]  rd,
    input  logic [31:0] wd,
    output logic [31:0] rd1,
    output logic [31:0] rd2
);

    logic [31:0] regs [0:31];
    integer i;

    always_ff @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'd0;
        end
        else if (we && (rd != 5'd0)) begin
            regs[rd] <= wd;
        end
    end

    // Write-back bypass:
    // If a register is being written and read in the same cycle,
    // return the new write-back value instead of the old stored value.
    assign rd1 = (rs1 == 5'd0) ? 32'd0 :
                 (we && (rd != 5'd0) && (rd == rs1)) ? wd :
                 regs[rs1];

    assign rd2 = (rs2 == 5'd0) ? 32'd0 :
                 (we && (rd != 5'd0) && (rd == rs2)) ? wd :
                 regs[rs2];

endmodule
