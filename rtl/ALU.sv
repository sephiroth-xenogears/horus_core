`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/28 00:07:18
// Design Name: 
// Module Name: ALU
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module alu(
    input  logic [31:0] a, b,
    input  logic [2:0]  alucontrol,
    output logic [31:0] result,
    output logic        zero
);
    logic [31:0] condinvb;  // 減算のときだけ反転した b
    logic [31:0] sum;       // 加算器の出力（加算にも減算にも使う）
    logic        v;         // オーバーフロー

    // TODO 1：減算のとき（alucontrol[0] が 1）だけ b を反転
    assign condinvb = alucontrol[0] ? ~b : b;

    // TODO 2：a + condinvb に、減算のときだけ 1 を足す（2 の補数）
    assign sum = a + condinvb + alucontrol[0];

    // TODO 3：同じ符号どうしを足したのに、結果の符号が変わったらオーバーフロー
    assign v = ~(a[31] ^ condinvb[31]) & (a[31] ^ sum[31]);

    always_comb begin
        case (alucontrol)
            3'b000:  result = sum;                    // 加算
            3'b001:  result = sum;                    // 減算
            3'b010:  result = a & b;                  // AND
            3'b011:  result = a | b;                  // OR
            3'b101:  result = {31'b0, sum[31] ^ v};   // TODO 4：slt
            default: result = 32'b0;
        endcase
    end

    assign zero = (result == 32'b0);
endmodule