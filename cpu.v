`timescale 1ns/1ns
module cpu(
    input clk,
    input reset
);
    wire [31:0] pc, pc_next, pc_plus4, pc_branch, instr;
    wire [31:0] read_data1, read_data2, imm, alu_b, alu_result, mem_read_data, write_back_data;
    wire reg_write, mem_read, mem_write, mem_to_reg, alu_src, branch, jump, zero;
    wire [1:0] alu_op;
    wire [3:0] alu_ctrl;

    wire [6:0] opcode = instr[6:0];
    wire [4:0] rd     = instr[11:7];
    wire [2:0] funct3 = instr[14:12];
    wire [4:0] rs1    = instr[19:15];
    wire [4:0] rs2    = instr[24:20];
    wire [6:0] funct7 = instr[31:25];

    assign pc_plus4   = pc + 4;
    assign pc_branch  = pc + imm;
    assign pc_next    = (branch && zero) ? pc_branch :
                        (jump)          ? pc_branch :
                                          pc_plus4;

    pc_reg pc_inst(.clk(clk), .reset(reset), .pc_next(pc_next), .pc(pc));

    imem imem_inst(.pc(pc), .instr(instr));

    regfile regfile_inst(
        .clk(clk), .reg_write(reg_write),
        .rs1(rs1), .rs2(rs2), .rd(rd),
        .write_data(write_back_data),
        .read_data1(read_data1), .read_data2(read_data2)
    );

    imm_gen imm_gen_inst(.instr(instr), .imm(imm));

    control control_inst(
        .opcode(opcode),
        .reg_write(reg_write), .mem_read(mem_read), .mem_write(mem_write),
        .mem_to_reg(mem_to_reg), .alu_src(alu_src), .branch(branch),
        .jump(jump), .alu_op(alu_op)
    );

    alu_control alu_control_inst(
        .alu_op(alu_op), .funct3(funct3), .funct7(funct7), .alu_ctrl(alu_ctrl)
    );

    assign alu_b = alu_src ? imm : read_data2;

    alu alu_inst(
        .a(read_data1), .b(alu_b), .alu_ctrl(alu_ctrl),
        .result(alu_result), .zero(zero)
    );

    dmem dmem_inst(
        .clk(clk), .mem_read(mem_read), .mem_write(mem_write),
        .addr(alu_result), .write_data(read_data2),
        .read_data(mem_read_data)
    );

    assign write_back_data = jump         ? pc_plus4 :
                              mem_to_reg   ? mem_read_data :
                                             alu_result;

endmodule
