`timescale 1ns/1ps
// =====================================================================
// imem / dmem for the single-cycle core
//
//   - LUTRAM first: read is combinational (data comes out in the same cycle).
//   - Port names follow BRAM style (en, we[3:0], addr, wdata, rdata),
//     so we can swap in a real BRAM later (ADR-002).
//   - addr is a BYTE address. One word = 4 bytes, so
//       word index = addr / 4 = addr[31:2]
//     e.g. addr 0x00 -> word 0, 0x04 -> word 1, 0x08 -> word 2
// =====================================================================

// instruction memory: read only, loaded from a hex file
module imem #(parameter DEPTH = 64, parameter INIT = "riscvtest.txt")(
    input  logic [31:0] addr,
    output logic [31:0] rdata
);
    logic [31:0] ram [0:DEPTH-1];
    initial $readmemh(INIT, ram);   // one 32-bit hex word per line

    assign rdata = ram[addr[31:2]]; // TODO: read the word at this byte address
endmodule

// data memory: write on the clock edge, read at any time
//   we[0] -> byte 0 (bits  7:0)    we[1] -> byte 1 (bits 15:8)
//   we[2] -> byte 2 (bits 23:16)   we[3] -> byte 3 (bits 31:24)
//   sw writes all 4 bytes: we = 4'b1111
//   (byte enables are ready for sb / sh later)
module dmem #(parameter DEPTH = 64)(
    input  logic        clk,
    input  logic        en,
    input  logic [3:0]  we,
    input  logic [31:0] addr,
    input  logic [31:0] wdata,
    output logic [31:0] rdata
);
    logic [31:0] ram [0:DEPTH-1];

    assign rdata = ram[addr[31:2]]; // TODO: same as imem

    always_ff @(posedge clk)
        if (en) begin
            if (we[0]) ram[addr[31:2]][7:0] <= wdata[7:0];
            if (we[1]) ram[addr[31:2]][15:8] <= wdata[15:8];
            if (we[2]) ram[addr[31:2]][23:16] <= wdata[23:16];
            if (we[3]) ram[addr[31:2]][31:24] <= wdata[31:24];// TODO: we[1], we[2], we[3]
        end
endmodule