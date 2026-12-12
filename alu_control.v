`timescale 1ns/1ns
module alu_control(
    input [1:0] alu_op,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg [3:0] alu_ctrl
);
    always @(*) begin
        case (alu_op)
            2'b00: alu_ctrl = 4'b0010; // loads/stores -> ADD (address calc)

            2'b01: alu_ctrl = 4'b0110; // branches -> SUB (compare via subtraction)

            2'b10: begin // R-type -> decode via funct3/funct7
                case (funct3)
                    3'b000: alu_ctrl = (funct7 == 7'b0100000) ? 4'b0110 : 4'b0010; // sub : add
                    3'b111: alu_ctrl = 4'b0000; // and
                    3'b110: alu_ctrl = 4'b0001; // or
                    3'b100: alu_ctrl = 4'b0011; // xor
                    3'b001: alu_ctrl = 4'b0100; // sll
                    3'b101: alu_ctrl = (funct7 == 7'b0100000) ? 4'b1000 : 4'b0101; // sra : srl
                    3'b010: alu_ctrl = 4'b0111; // slt
                    3'b011: alu_ctrl = 4'b1001; // sltu
                    default: alu_ctrl = 4'b0010;
                endcase
            end

            2'b11: begin // I-type ALU (addi, andi, etc) -> funct3 decides, no funct7 (except shifts)
                case (funct3)
                    3'b000: alu_ctrl = 4'b0010; // addi
                    3'b111: alu_ctrl = 4'b0000; // andi
                    3'b110: alu_ctrl = 4'b0001; // ori
                    3'b100: alu_ctrl = 4'b0011; // xori
                    3'b001: alu_ctrl = 4'b0100; // slli
                    3'b101: alu_ctrl = (funct7 == 7'b0100000) ? 4'b1000 : 4'b0101; // srai : srli
                    3'b010: alu_ctrl = 4'b0111; // slti
                    3'b011: alu_ctrl = 4'b1001; // sltiu
                    default: alu_ctrl = 4'b0010;
                endcase
            end

            default: alu_ctrl = 4'b0010;
        endcase
    end
endmodule
