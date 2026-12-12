`timescale 1ns/1ps
module imem_tb;
    reg [31:0] pc;
    wire [31:0] instr;

    imem uut(.pc(pc), .instr(instr));

    initial begin
        pc = 0; #10;
        $display("instr[0] = %h (expect 00500093)", instr);
        pc = 4; #10;
        $display("instr[1] = %h (expect 00a00113)", instr);
        pc = 8; #10;
        $display("instr[2] = %h (expect 002081b3)", instr);
        $finish;
    end
endmodule
