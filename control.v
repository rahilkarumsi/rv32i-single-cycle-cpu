`timescale 1ns/1ns
module control(
    input [6:0] opcode,
    output reg reg_write,
    output reg mem_read,
    output reg mem_write,
    output reg mem_to_reg,
    output reg alu_src,
    output reg branch,
    output reg jump,
    output reg [1:0] alu_op
);
    // alu_op codes (coarse category, refined later by alu_control using funct3/funct7):
    // 00 = ADD (used by loads/stores/jal address calc)
    // 01 = SUB/compare (used by branches)
    // 10 = R-type (funct3/funct7 decide the actual op)
    // 11 = I-type ALU (addi etc — funct3 decides the op, no funct7)

    always @(*) begin
        // defaults — safe "do nothing" state, overridden per opcode below
        reg_write   = 0;
        mem_read    = 0;
        mem_write   = 0;
        mem_to_reg  = 0;
        alu_src     = 0;
        branch      = 0;
        jump        = 0;
        alu_op      = 2'b00;

        case (opcode)
            7'b0110011: begin // R-type: add, sub, and, or, xor, sll, srl, sra, slt
                reg_write = 1;
                alu_src   = 0;
                alu_op    = 2'b10;
            end

            7'b0010011: begin // I-type ALU: addi, slti, etc
                reg_write = 1;
                alu_src   = 1;
                alu_op    = 2'b11;
            end

            7'b0000011: begin // lw
                reg_write  = 1;
                alu_src    = 1;
                mem_read   = 1;
                mem_to_reg = 1;
                alu_op     = 2'b00;
            end

            7'b0100011: begin // sw
                alu_src   = 1;
                mem_write = 1;
                alu_op    = 2'b00;
            end

            7'b1100011: begin // beq, bne, etc
                branch = 1;
                alu_src = 0;
                alu_op  = 2'b01;
            end

            7'b1101111: begin // jal
                reg_write = 1;
                jump      = 1;
            end

            default: ; // leave everything at safe defaults
        endcase
    end
endmodule
