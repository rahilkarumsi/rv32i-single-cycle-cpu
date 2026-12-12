`timescale 1ns/1ps
module regfile_tb;
    reg clk = 0;
    reg reg_write = 0;
    reg [4:0] rs1, rs2, rd;
    reg [31:0] write_data;
    wire [31:0] read_data1, read_data2;

    regfile uut(
        .clk(clk),
        .reg_write(reg_write),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        // Test 1: write 42 into x5, then read it back
        rd = 5; write_data = 42; reg_write = 1;
        #10;
        reg_write = 0;
        rs1 = 5;
        #10;
        $display("Test 1: x5 = %d (expect 42)", read_data1);

        // Test 2: try writing to x0, confirm it stays 0
        rd = 0; write_data = 999; reg_write = 1;
        #10;
        reg_write = 0;
        rs1 = 0;
        #10;
        $display("Test 2: x0 = %d (expect 0)", read_data1);

        // Test 3: write to x10, read from both ports simultaneously
        rd = 10; write_data = 123; reg_write = 1;
        #10;
        reg_write = 0;
        rs1 = 5; rs2 = 10;
        #10;
        $display("Test 3: x5 = %d (expect 42), x10 = %d (expect 123)", read_data1, read_data2);

        #10 $finish;
    end
endmodule
