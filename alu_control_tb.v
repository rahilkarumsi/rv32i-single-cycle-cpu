`timescale 1ns/1ns
module alu_control_tb;
    reg [1:0] alu_op;
    reg [2:0] funct3;
    reg [6:0] funct7;
    wire [3:0] alu_ctrl;

    alu_control uut(.alu_op(alu_op), .funct3(funct3), .funct7(funct7), .alu_ctrl(alu_ctrl));

    initial begin
        // lw/sw address calc -> ADD
        alu_op = 2'b00; funct3 = 3'b000; funct7 = 7'b0000000; #10;
        $display("Load/store: alu_ctrl = %b (expect 0010 ADD)", alu_ctrl);

        // beq -> SUB
        alu_op = 2'b01; funct3 = 3'b000; funct7 = 7'b0000000; #10;
        $display("Branch: alu_ctrl = %b (expect 0110 SUB)", alu_ctrl);

        // R-type add
        alu_op = 2'b10; funct3 = 3'b000; funct7 = 7'b0000000; #10;
        $display("R-type add: alu_ctrl = %b (expect 0010 ADD)", alu_ctrl);

        // R-type sub
        alu_op = 2'b10; funct3 = 3'b000; funct7 = 7'b0100000; #10;
        $display("R-type sub: alu_ctrl = %b (expect 0110 SUB)", alu_ctrl);

        // R-type and
        alu_op = 2'b10; funct3 = 3'b111; funct7 = 7'b0000000; #10;
        $display("R-type and: alu_ctrl = %b (expect 0000 AND)", alu_ctrl);

        // R-type slt
        alu_op = 2'b10; funct3 = 3'b010; funct7 = 7'b0000000; #10;
        $display("R-type slt: alu_ctrl = %b (expect 0111 SLT)", alu_ctrl);

        // I-type addi
        alu_op = 2'b11; funct3 = 3'b000; funct7 = 7'b0000000; #10;
        $display("I-type addi: alu_ctrl = %b (expect 0010 ADD)", alu_ctrl);

        // I-type srai (needs funct7 even though it's I-type)
        alu_op = 2'b11; funct3 = 3'b101; funct7 = 7'b0100000; #10;
        $display("I-type srai: alu_ctrl = %b (expect 1000 SRA)", alu_ctrl);

        $finish;
    end
endmodule
