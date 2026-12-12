# Single-Cycle RV32I CPU in Verilog

A single-cycle RISC-V (RV32I subset) processor written from scratch in Verilog. Each module was built and tested on its own before being wired into the full datapath. The CPU then runs a small assembled program end to end in simulation.

## Results

Running the full CPU on `program.hex` (Icarus Verilog):

```
x1 =  5 (expect 5)
x2 = 10 (expect 10)
x3 = 15 (expect 15)
x5 = 10 (expect 10, loaded back from memory)
```

The test program:

| Address | Hex        | Instruction        | What it checks                 |
|---------|------------|--------------------|--------------------------------|
| 0x00    | `00500093` | `addi x1, x0, 5`   | I-type ALU, immediate path     |
| 0x04    | `00a00113` | `addi x2, x0, 10`  | I-type ALU                     |
| 0x08    | `002081b3` | `add  x3, x1, x2`  | R-type ALU, both register reads |
| 0x0C    | `0021a223` | `sw   x2, 4(x3)`   | S-type immediate, data memory write |
| 0x10    | `0041a283` | `lw   x5, 4(x3)`   | Load path, memory-to-register writeback |
| 0x14–0x20 | `00000013` | `nop` (`addi x0, x0, 0`) | Padding so fetches past the program stay defined |

## Architecture

```
          +--------+     +------+     +-----------+
  pc ---> | pc_reg | --> | imem | --> |  decode   |  opcode / rd / rs1 / rs2 / funct3 / funct7
          +--------+     +------+     +-----------+
              ^                         |     |     |
              |                         v     v     v
              |                  +---------+ +---------+ +---------+
              |                  | control | | regfile | | imm_gen |
              |                  +---------+ +---------+ +---------+
              |                       |           |           |
              |                  +-------------+  |   ALUSrc mux
              |                  | alu_control |  |     |
              |                  +-------------+  v     v
              |                         +-----> [   alu   ] --> zero
              |                                     |
              |                                     v
              |                                 [  dmem  ]
              |                                     |
              +---- next-PC mux                 writeback mux (ALU / memory / PC+4) --> regfile
                   (PC+4 / branch / jump)
```

Decoding happens in two levels. `control` looks at the opcode and picks a coarse `alu_op` category: load/store, branch, R-type or I-type. `alu_control` then uses `funct3`/`funct7` to choose the exact ALU operation.

## Modules

| File             | Module      | What it does | Tested by |
|------------------|-------------|--------------|-----------|
| `pc_reg.v`       | PC register | 32-bit program counter with async reset | `pc_reg_tb.v`: sequential +4 steps and a jump |
| `imem.v`         | Instruction memory | 256-word ROM loaded from `program.hex`, word-addressed | `imem_tb.v` |
| `regfile.v`      | Register file | 32 x 32-bit, 2 read ports / 1 write port, x0 hardwired to 0 | `regfile_tb.v`: write/read, x0 write ignored, dual-port read |
| `imm_gen.v`      | Immediate generator | Sign-extended immediates for I, S, B, U and J formats | `imm_gen_tb.v`: one case per format, plus a negative immediate |
| `control.v`      | Main control | Opcode → RegWrite, ALUSrc, MemRead/Write, MemToReg, Branch, Jump, ALUOp | `control_tb.v` |
| `alu_control.v`  | ALU control | ALUOp + funct3/funct7 → 4-bit ALU operation | `alu_control_tb.v` |
| `alu.v`          | ALU | ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU, plus zero flag | `alu_tb.v`: zero flag, signed vs. unsigned compare |
| `dmem.v`         | Data memory | 256-word RAM, combinational read, synchronous write | Tested through the full CPU run (`sw`/`lw`) |
| `cpu.v`          | Top level | Wires the datapath together, next-PC and writeback muxes | `cpu_tb.v`: full program |

## Supported instructions

- **R-type:** `add sub and or xor sll srl sra slt sltu`
- **I-type ALU:** `addi andi ori xori slli srli srai slti sltiu`
- **Memory:** `lw sw`
- **Control flow:** `beq` (taken when the ALU's SUB result is zero), `jal`

The immediate generator also decodes the U-type and `jalr` formats, but the control unit doesn't use them yet.

## Running it

You need [Icarus Verilog](https://steveicarus.github.io/iverilog/). To view waveforms, use [Surfer](https://surfer-project.org/) or GTKWave.

Full CPU:

```sh
iverilog -o cpu_sim -s cpu_tb *.v
vvp cpu_sim          # writes cpu.vcd
surfer cpu.vcd       # optional: view the waveform
```

Single module, for example the ALU:

```sh
iverilog -o alu_sim alu.v alu_tb.v
vvp alu_sim
```

To run your own program, put one 32-bit instruction per line, in hex, in `program.hex`.

## What I'd add next

- The rest of the branch types (`bne`, `blt`, `bge`, ...) using `funct3`, plus `jalr`, `lui` and `auipc`
- Byte and halfword loads and stores
- A 5-stage pipeline with forwarding and hazard detection
- Running the design on an FPGA
