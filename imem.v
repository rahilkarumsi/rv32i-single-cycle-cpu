`timescale 1ns/1ns
module imem(
    input [31:0] pc,
    output [31:0] instr
);
    reg [31:0] memory [0:255]; // 256 words = 1KB

    initial begin
        $readmemh("program.hex", memory);
    end

    // word-addressed: pc is a byte address, divide by 4
    assign instr = memory[pc[31:2]];
endmodule
