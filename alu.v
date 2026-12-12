`timescale 1ns/1ns
module alu(
    input [31:0] a,
    input [31:0] b,
    input [3:0] alu_ctrl,
    output reg [31:0] result,
    output zero
);
    // alu_ctrl codes:
    // 0000 = AND   0001 = OR    0010 = ADD   0110 = SUB
    // 0111 = SLT   0011 = XOR   0100 = SLL   0101 = SRL
    // 1000 = SRA   1001 = SLTU

    always @(*) begin
        case (alu_ctrl)
            4'b0000: result = a & b;
            4'b0001: result = a | b;
            4'b0010: result = a + b;
            4'b0110: result = a - b;
            4'b0111: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            4'b0011: result = a ^ b;
            4'b0100: result = a << b[4:0];
            4'b0101: result = a >> b[4:0];
            4'b1000: result = $signed(a) >>> b[4:0];
            4'b1001: result = (a < b) ? 32'd1 : 32'd0;
            default: result = 32'b0;
        endcase
    end

    assign zero = (result == 32'b0);
endmodule
