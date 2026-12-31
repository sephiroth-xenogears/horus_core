`timescale 1ns/1ps
// =====================================================================
// Small parts for the datapath
//
//   flopr : a register with reset. Holds the PC.
//   mux2  : choose 1 of 2 inputs  (pcmux, srcbmux)
//   mux3  : choose 1 of 3 inputs  (resultmux)
//
//   WIDTH is a parameter: the datapath uses them as  flopr #(32), mux2 #(32) ...
// =====================================================================

// register with reset (active-high, asynchronous; see ADR-002)
//   reset = 1        -> q becomes 0 at once
//   rising clock edge -> q takes d
module flopr #(parameter WIDTH = 8)(
    input  logic             clk, reset,
    input  logic [WIDTH-1:0] d,
    output logic [WIDTH-1:0] q
);
    always_ff @(posedge clk, posedge reset)
        if (reset) q <= '0;      // '0 = all bits 0, whatever WIDTH is
        else       q <= d;      // TODO
endmodule

// 2-input mux:  s = 0 -> d0,  s = 1 -> d1
module mux2 #(parameter WIDTH = 8)(
    input  logic [WIDTH-1:0] d0, d1,
    input  logic             s,
    output logic [WIDTH-1:0] y
);
    assign y = s ? d1: d0;// TODO
endmodule

// 3-input mux:  s = 00 -> d0,  01 -> d1,  10 -> d2
//   (same numbers as resultsrc: 00 ALU result, 01 memory data, 10 PC+4)
module mux3 #(parameter WIDTH = 8)(
    input  logic [WIDTH-1:0] d0, d1, d2,
    input  logic [1:0]       s,
    output logic [WIDTH-1:0] y
);
    assign y = s[1] ? d2 : (s[0] ? d1 : d0); // TODO
endmodule