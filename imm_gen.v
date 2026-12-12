`timescale 1ns/1ps
module imm_gen(
    input [31:0] instr,
    output reg [31:0] imm
);
    wire [6:0] opcode = instr[6:0];

    always @(*) begin
        case (opcode)
            // I-type: addi, lw, jalr — imm[11:0] = instr[31:20]
            7'b0010011, 7'b0000011, 7'b1100111:
                imm = {{20{instr[31]}}, instr[31:20]};

            // S-type: sw — imm[11:5] = instr[31:25], imm[4:0] = instr[11:7]
            7'b0100011:
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            // B-type: beq, bne, etc — imm[12|10:5|4:1|11], shifted left 1
            7'b1100011:
                imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};

            // U-type: lui, auipc — imm[31:12] = instr[31:12], lower 12 bits = 0
            7'b0110111, 7'b0010111:
                imm = {instr[31:12], 12'b0};

            // J-type: jal — imm[20|10:1|11|19:12], shifted left 1
            7'b1101111:
                imm = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};

            default:
                imm = 32'b0;
        endcase
    end
endmodule
