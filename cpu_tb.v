`timescale 1ns/1ns
module cpu_tb;
    reg clk = 0;
    reg reset = 1;

    cpu uut(.clk(clk), .reset(reset));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("cpu.vcd");
        $dumpvars(0, cpu_tb);
        $dumpvars(0, uut.regfile_inst.registers[1], uut.regfile_inst.registers[2], uut.regfile_inst.registers[3], uut.regfile_inst.registers[5]);

        #12 reset = 0;
        #60;

        $display("x1 = %d (expect 5)",  uut.regfile_inst.registers[1]);
        $display("x2 = %d (expect 10)", uut.regfile_inst.registers[2]);
        $display("x3 = %d (expect 15)", uut.regfile_inst.registers[3]);
        $display("x5 = %d (expect 10, loaded back from memory)", uut.regfile_inst.registers[5]);

        $finish;
    end
endmodule
