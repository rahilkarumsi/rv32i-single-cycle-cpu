`timescale 1ns/1ns
module alu_tb;
    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;

    alu uut(.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    initial begin
        // ADD
        a = 10; b = 5; alu_ctrl = 4'b0010; #10;
        $display("ADD: 10 + 5 = %d (expect 15)", result);

        // SUB
        a = 10; b = 5; alu_ctrl = 4'b0110; #10;
        $display("SUB: 10 - 5 = %d (expect 5)", result);

        // SUB resulting in zero (test zero flag)
        a = 7; b = 7; alu_ctrl = 4'b0110; #10;
        $display("SUB: 7 - 7 = %d (expect 0), zero flag = %b (expect 1)", result, zero);

        // AND
        a = 12; b = 10; alu_ctrl = 4'b0000; #10;
        $display("AND: 12 & 10 = %d (expect 8)", result);

        // OR
        a = 12; b = 10; alu_ctrl = 4'b0001; #10;
        $display("OR: 12 | 10 = %d (expect 14)", result);

        // SLT (signed less-than)
        a = -5; b = 3; alu_ctrl = 4'b0111; #10;
        $display("SLT: -5 < 3 = %d (expect 1)", result);

        // SLTU (unsigned less-than) — -5 as unsigned is huge, so this should be 0
        a = -5; b = 3; alu_ctrl = 4'b1001; #10;
        $display("SLTU: (unsigned)-5 < 3 = %d (expect 0)", result);

        $finish;
    end
endmodule
