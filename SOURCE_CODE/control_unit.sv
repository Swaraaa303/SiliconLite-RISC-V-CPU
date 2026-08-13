module control_unit (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,

    output logic       reg_write,
    output logic       alu_src,
    output logic       mem_read,
    output logic       mem_write,
    output logic       mem_to_reg,
    output logic       branch,
    output logic       branch_ne,
    output logic [3:0] alu_ctrl
);

    always_comb begin
        reg_write  = 1'b0;
        alu_src    = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;
        branch     = 1'b0;
        branch_ne  = 1'b0;
        alu_ctrl   = 4'b0000;

        case (opcode)

            // R-type
            7'b0110011: begin
                reg_write = 1'b1;

                case ({funct7, funct3})
                    10'b0000000_000: alu_ctrl = 4'b0000; // ADD
                    10'b0100000_000: alu_ctrl = 4'b0001; // SUB
                    10'b0000000_111: alu_ctrl = 4'b0010; // AND
                    10'b0000000_110: alu_ctrl = 4'b0011; // OR
                    10'b0000000_100: alu_ctrl = 4'b0100; // XOR
                    default:         alu_ctrl = 4'b0000;
                endcase
            end

            // ADDI
            7'b0010011: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_ctrl  = 4'b0000;
            end

            // LW
            7'b0000011: begin
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                mem_read   = 1'b1;
                mem_to_reg = 1'b1;
                alu_ctrl   = 4'b0000;
            end

            // SW
            7'b0100011: begin
                alu_src   = 1'b1;
                mem_write = 1'b1;
                alu_ctrl  = 4'b0000;
            end

            // Branches
            7'b1100011: begin
                branch = 1'b1;
                alu_ctrl = 4'b0001; // SUB for comparison

                if (funct3 == 3'b000)
                    branch_ne = 1'b0; // BEQ
                else if (funct3 == 3'b001)
                    branch_ne = 1'b1; // BNE
                else
                    branch = 1'b0;
            end

            default: begin
                // NOP / unsupported instruction
            end

        endcase
    end

endmodule
