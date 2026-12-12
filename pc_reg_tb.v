`timescale 1ns/1ps
module pc_reg_tb;
    reg clk = 0;
    reg reset = 1;
    reg [31:0] pc_next;
    wire [31:0] pc;

    pc_reg uut(.clk(clk), .reset(reset), .pc_next(pc_next), .pc(pc));

    always #5 clk = ~clk;

    initial begin
        #2 reset = 0;
        pc_next = pc + 4;
        #10 pc_next = pc + 4;
        $display("pc = %d (expect 4)", pc);
        #10 pc_next = pc + 4;
        $display("pc = %d (expect 8)", pc);
        #10 pc_next = 100; // simulate a jump
        $display("pc = %d (expect 12)", pc);
        #10;
        $display("pc = %d (expect 100, jump landed)", pc);
        #5 $finish;
    end
endmodule
