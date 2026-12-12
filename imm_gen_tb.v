`timescale 1ns/1ns
module imm_gen_tb;
    reg [31:0] instr;
    wire [31:0] imm;

    imm_gen uut(.instr(instr), .imm(imm));

    initial begin
        // addi x1, x2, 5  -> I-type, imm = 5
        // opcode=0010011, funct3=000, rd=00001, rs1=00010, imm=000000000101
        instr = 32'b000000000101_00010_000_00001_0010011;
        #10;
        $display("I-type (addi, imm=5): imm = %d (expect 5)", $signed(imm));

        // addi x1, x2, -8 -> I-type, imm = -8 (negative, tests sign extension)
        instr = {12'b111111111000, 5'd2, 3'b000, 5'd1, 7'b0010011};
        #10;
        $display("I-type (addi, imm=-8): imm = %d (expect -8)", $signed(imm));

        // sw x3, 20(x4)  -> S-type, imm = 20
        // imm[11:5]=0000000, rs2=00011, rs1=00100, funct3=010, imm[4:0]=10100, opcode=0100011
        instr = {7'b0000000, 5'd3, 5'd4, 3'b010, 5'b10100, 7'b0100011};
        #10;
        $display("S-type (sw, imm=20): imm = %d (expect 20)", $signed(imm));

        // beq x1, x2, 16 -> B-type, imm = 16
        instr = {1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b1000, 1'b0, 7'b1100011};
        #10;
        $display("B-type (beq, imm=16): imm = %d (expect 16)", $signed(imm));

        // lui x5, 0x12345 -> U-type, imm = 0x12345000
        instr = {20'h12345, 5'd5, 7'b0110111};
        #10;
        $display("U-type (lui, imm=0x12345000): imm = %h (expect 12345000)", imm);

        // jal x1, 100 -> J-type, imm = 100
        instr = {1'b0, 10'd50, 1'b0, 8'b0, 5'd1, 7'b1101111};
        #10;
        $display("J-type (jal, imm=100): imm = %d (expect 100)", $signed(imm));

        $finish;
    end
endmodule
