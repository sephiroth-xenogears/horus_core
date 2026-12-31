`timescale 1ns/1ps
// =====================================================================
// datapath (single-cycle RV32I, Harris style)
//
//   Wires the parts together:
//     flopr, adder x2, mux2 x2, mux3  (parts.sv + adder below)
//     regfile, extend, alu            (regfile.sv, extend.sv, alu.sv)
//
//   The switches (resultsrc, pcsrc, alusrc, ...) come from the controller.
//   imem and dmem are outside: they are connected in top.
// =====================================================================

// adder: y = a + b   (used for PC+4 and PC+imm)
module adder(
    input  logic [31:0] a, b,
    output logic [31:0] y
);
    assign y = a + b;
endmodule

module datapath(
    input  logic        clk, reset,
    // switches from the controller
    input  logic [1:0]  resultsrc,
    input  logic        pcsrc, alusrc,
    input  logic        regwrite,
    input  logic [1:0]  immsrc,
    input  logic [2:0]  alucontrol,
    output logic        zero,          // to the controller (for beq)
    // to / from imem
    output logic [31:0] pc,
    input  logic [31:0] instr,
    // to / from dmem
    output logic [31:0] aluresult,     // also the dmem address
    output logic [31:0] writedata,     // rs2 value, written to dmem by sw
    input  logic [31:0] readdata       // dmem data, used by lw
);
    // wires inside the datapath
    logic [31:0] pcnext, pcplus4, pctarget;
    logic [31:0] immext;
    logic [31:0] srca, srcb;
    logic [31:0] result;

    // ---------------- next PC ----------------
    // example: the PC register (done)
    flopr #(32) pcreg(.clk(clk), .reset(reset), .d(pcnext), .q(pc));

    adder      pcadd4     (.a(pc), .b(32'd4),    .y(pcplus4));;// TODO 1  pcadd4      : pcplus4  = pc + 4            (adder)
    adder      pcaddbranch(.a(pc), .b(immext),    .y(pctarget));   // TODO 2  pcaddbranch : pctarget = pc + immext       (adder)
    mux2 #(32) pcmux      (.d0(pcplus4), .d1(pctarget), .s(pcsrc), .y(pcnext));// TODO 3  pcmux       : pcnext   = pcsrc ? pctarget : pcplus4   (mux2 #(32))

    // ---------------- register file ----------------
    regfile rf(.clk(clk), .we3(regwrite),
           .a1(instr[19:15]), .a2(instr[24:20]), .a3(instr[11:7]),
           .wd3(result), .rd1(srca), .rd2(writedata));// TODO 4  rf  : read rs1 -> srca, read rs2 -> writedata, write result to rd
    //               rs1 = instr[19:15], rs2 = instr[24:20], rd = instr[11:7]
    //               (regfile: clk, we3, a1, a2, a3, wd3, rd1, rd2)

    extend ext(.instr(instr[31:7]), .immsrc(immsrc), .immext(immext));// TODO 5  ext : immext from instr[31:7] and immsrc   (extend)

    // ---------------- ALU ----------------
    mux2 #(32) srcbmux(.d0(writedata), .d1(immext), .s(alusrc), .y(srcb));// TODO 6  srcbmux : srcb = alusrc ? immext : writedata   (mux2 #(32))
    alu        u_alu  (.a(srca), .b(srcb), .alucontrol(alucontrol), .result(aluresult), .zero(zero));// TODO 7  alu     : aluresult = srca (op) srcb, and zero (alu)

    // ---------------- result ----------------
    mux3 #(32) resultmux(.d0(aluresult), .d1(readdata), .d2(pcplus4), .s(resultsrc), .y(result));// TODO 8  resultmux : result = 00 aluresult, 01 readdata, 10 pcplus4   (mux3 #(32))

endmodule