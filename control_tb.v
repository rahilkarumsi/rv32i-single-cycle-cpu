`timescale 1ns/1ns
module control_tb;
    reg [6:0] opcode;
    wire reg_write, mem_read, mem_write, mem_to_reg, alu_src, branch, jump;
    wire [1:0] alu_op;

    control uut(
        .opcode(opcode),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .alu_src(alu_src),
        .branch(branch),
        .jump(jump),
        .alu_op(alu_op)
    );

    initial begin
        // R-type
        opcode = 7'b0110011; #10;
        $display("R-type: RegWrite=%b ALUSrc=%b ALUOp=%b (expect 1,0,10)", reg_write, alu_src, alu_op);

        // I-type ALU (addi)
        opcode = 7'b0010011; #10;
        $display("I-type: RegWrite=%b ALUSrc=%b ALUOp=%b (expect 1,1,11)", reg_write, alu_src, alu_op);

        // lw
        opcode = 7'b0000011; #10;
        $display("lw: RegWrite=%b MemRead=%b MemToReg=%b ALUSrc=%b (expect 1,1,1,1)", reg_write, mem_read, mem_to_reg, alu_src);

        // sw
        opcode = 7'b0100011; #10;
        $display("sw: MemWrite=%b ALUSrc=%b RegWrite=%b (expect 1,1,0)", mem_write, alu_src, reg_write);

        // beq
        opcode = 7'b1100011; #10;
        $display("beq: Branch=%b ALUOp=%b RegWrite=%b (expect 1,01,0)", branch, alu_op, reg_write);

        // jal
        opcode = 7'b1101111; #10;
        $display("jal: Jump=%b RegWrite=%b (expect 1,1)", jump, reg_write);

        $finish;
    end
endmodule
