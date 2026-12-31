`timescale 1ns/1ps
// =====================================================================
// Single-cycle RV32I: the last two layers (Harris style, ADR-002)
//
//   riscvsingle = controller + datapath          (the core)
//   top         = riscvsingle + imem + dmem      (the whole computer)
//
//   reset is active-high here. Inverting it for the board button is
//   done later, in the board-level top.
// =====================================================================

// ---------------------------------------------------------------------
// riscvsingle: the core. The controller looks at the instruction and
// sets the switches; the datapath moves the data.
// ---------------------------------------------------------------------
module riscvsingle(
    input  logic        clk, reset,
    output logic [31:0] pc,          // to imem
    input  logic [31:0] instr,       // from imem
    output logic        memwrite,    // to dmem
    output logic [31:0] aluresult,   // to dmem (address)
    output logic [31:0] writedata,   // to dmem (data for sw)
    input  logic [31:0] readdata     // from dmem (data for lw)
);
    // switches: controller -> datapath   (zero goes the other way)
    logic       alusrc, regwrite, jump, zero, pcsrc;
    logic [1:0] resultsrc, immsrc;
    logic [2:0] alucontrol;

    controller c(instr[6:0], instr[14:12], instr[30], zero, resultsrc, memwrite,
                pcsrc, alusrc, regwrite, jump, immsrc, alucontrol);// TODO 1  controller c
    //   op = instr[6:0], funct3 = instr[14:12], funct7b5 = instr[30]
    //   (controller: op, funct3, funct7b5, zero,
    //                resultsrc, memwrite, pcsrc, alusrc, regwrite, jump, immsrc, alucontrol)
    datapath dp(clk, reset, resultsrc, pcsrc, alusrc, regwrite, immsrc, alucontrol,
                 zero, pc, instr, aluresult, writedata, readdata);// TODO 2  datapath dp
    //   (datapath: clk, reset, resultsrc, pcsrc, alusrc, regwrite, immsrc, alucontrol,
    //              zero, pc, instr, aluresult, writedata, readdata)

endmodule

// ---------------------------------------------------------------------
// top: the core with its two memories.
//   The outputs let the testbench watch every store (sw).
// ---------------------------------------------------------------------
module top(
    input  logic        clk, reset,
    output logic [31:0] writedata, dataadr,
    output logic        memwrite
);
    logic [31:0] pc, instr, readdata;

    riscvsingle rvsingle(.clk(clk), .reset(reset), .pc(pc), .instr(instr),
                     .memwrite(memwrite), .aluresult(dataadr),
                     .writedata(writedata), .readdata(readdata));// TODO 3  riscvsingle rvsingle
    //   the dmem address is called dataadr here (= aluresult inside the core)

    imem imem(.addr(pc), .rdata(instr));// TODO 4  imem imem
    //   (imem: addr, rdata)   address = pc, data = instr

    dmem dmem(.clk(clk), .en(1'b1) , .we({4{memwrite}}), .addr(dataadr), .wdata(writedata), .rdata(readdata));// TODO 5  dmem dmem
    //   (dmem: clk, en, we[3:0], addr, wdata, rdata)
    //   en = 1'b1 (always enabled)
    //   we = all 4 bytes when memwrite = 1 (sw), else none:  {4{memwrite}}

endmodule