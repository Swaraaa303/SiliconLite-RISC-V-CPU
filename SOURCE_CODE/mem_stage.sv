module mem_stage (
    input  logic        clk,

    input  logic [31:0] alu_result,
    input  logic [31:0] store_data,

    input  logic        mem_read,
    input  logic        mem_write,

    output logic [31:0] read_data
);

    data_mem dmem (
        .clk        (clk),
        .mem_read   (mem_read),
        .mem_write  (mem_write),
        .addr       (alu_result),
        .write_data (store_data),
        .read_data  (read_data)
    );

endmodule
