`timescale 1ns/1ps
// =====================================================================
// controller = main decoder + ALU decoder + PCSrc logic
//
//   Rule for this project: don't-care -> 0 (not x).
//   Same instruction -> same signals every time, so the trace of the
//   single-cycle and the pipelined core can be compared bit by bit (ADR-002).
// =====================================================================
module controller(
    input  logic [6:0] op,
    input  logic [2:0] funct3,
    input  logic       funct7b5,
    input  logic       zero,
    output logic [1:0] resultsrc,
    output logic       memwrite,
    output logic       pcsrc, alusrc,
    output logic       regwrite, jump,
    output logic [1:0] immsrc,
    output logic [2:0] alucontrol
);
    logic [1:0] aluop;
    logic       branch;

    maindec md(.*);
    aludec  ad(.opb5(op[5]), .*);

    // Next PC is "PC + imm" when: beq and the ALU result is zero, or jal.
    assign pcsrc = (branch & zero) | jump; // TODO
endmodule

// =====================================================================
// main decoder: look at op, set the switches for each part.
//
//   signal    | meaning when 1 (or the value)
//   ----------+---------------------------------------------------------
//   regwrite  | write the result to rd
//   immsrc    | immediate type for extend: 00 I, 01 S, 10 B, 11 J
//   alusrc    | ALU input B = immediate (0: = register rs2)
//   memwrite  | write to data memory
//   resultsrc | what goes to rd: 00 ALU result, 01 memory data, 10 PC+4
//   branch    | this is a conditional branch (beq)
//   aluop     | hint for the ALU decoder: 00 add, 01 sub, 10 look at funct3
//   jump      | always jump (jal)
// =====================================================================
module maindec(
    input  logic [6:0] op,
    output logic [1:0] resultsrc,
    output logic       memwrite, branch, alusrc, regwrite, jump,
    output logic [1:0] immsrc, aluop
);
    logic [10:0] controls;
    assign {regwrite, immsrc, alusrc, memwrite, resultsrc, branch, aluop, jump} = controls;

    always_comb
        case (op)
            //                       rw imm as mw res br aop j
            7'b0000011: controls = 11'b1_00_1_0_01_0_00_0; // lw     : rd = mem[rs1 + imm(I)]
            7'b0110011: controls = 11'b1_00_0_0_00_0_10_0; // R-type : rd = rs1 op rs2
            7'b0100011: controls = 11'b0_01_1_1_00_0_00_0; // sw     : mem[rs1 + imm(S)] = rs2   TODO
            7'b1100011: controls = 11'b0_10_0_0_00_1_01_0; // beq    : if (rs1 - rs2 == 0) jump  TODO
            7'b0010011: controls = 11'b1_00_1_0_00_0_10_0; // I-ALU  : rd = rs1 op imm(I)        TODO
            7'b1101111: controls = 11'b1_11_0_0_10_0_00_1; // jal    : rd = PC+4, jump           TODO
            default:    controls = 11'b0_00_0_0_00_0_00_0;
        endcase
endmodule

// =====================================================================
// ALU decoder: aluop + funct3 (+ funct7b5) -> alucontrol
//   alucontrol: 000 add, 001 sub, 010 and, 011 or, 101 slt
//
//   funct3 | R-type     | I-type
//   -------+------------+--------
//   000    | add / sub  | addi
//   010    | slt        | slti
//   110    | or         | ori
//   111    | and        | andi
//
//   sub is "funct3 = 000 AND funct7b5 = 1 AND R-type (op[5] = 1)".
//   addi with a negative immediate also has instr[30] = 1, so op[5] is needed.
// =====================================================================
module aludec(
    input  logic       opb5,
    input  logic [2:0] funct3,
    input  logic       funct7b5,
    input  logic [1:0] aluop,
    output logic [2:0] alucontrol
);
    logic rtypesub;
    assign rtypesub = funct7b5 & opb5;

    always_comb
        case (aluop)
            2'b00:   alucontrol = 3'b000;              // lw, sw, jal: add
            2'b01:   alucontrol = 3'b001;              // beq: sub
            default: case (funct3)                     // R-type, I-type
                3'b000:  alucontrol = rtypesub ? 3'b001 : 3'b000;
                3'b010:  alucontrol = 3'b101;          // TODO
                3'b110:  alucontrol = 3'b011;          // TODO
                3'b111:  alucontrol = 3'b010;          // TODO
                default: alucontrol = 3'b000;
            endcase
        endcase
endmodule