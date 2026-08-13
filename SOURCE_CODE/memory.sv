module instr_mem #(
    parameter DEPTH = 256
) (
    input  logic [31:0] addr,
    output logic [31:0] instr
);

    logic [31:0] mem [0:DEPTH-1];

    assign instr = mem[addr[9:2]];

    initial begin
        for (int i = 0; i < DEPTH; i++)
            mem[i] = 32'h00000013; // NOP
    end

endmodule


module data_mem #(
    parameter DEPTH = 256
) (
    input  logic        clk,
    input  logic        mem_read,
    input  logic        mem_write,
    input  logic [31:0] addr,
    input  logic [31:0] write_data,
    output logic [31:0] read_data
);

    logic [31:0] mem [0:DEPTH-1];

    assign read_data = mem_read ? mem[addr[9:2]] : 32'd0;

    always_ff @(posedge clk) begin
        if (mem_write)
            mem[addr[9:2]] <= write_data;
    end

endmodule
