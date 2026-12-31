`timescale 1ns/1ps
module regfile(
    input  logic        clk,
    input  logic        we3,          // 書き込み許可
    input  logic [4:0]  a1, a2, a3,   // 読み出しアドレス 2 つ、書き込みアドレス 1 つ
    input  logic [31:0] wd3,          // 書き込むデータ
    output logic [31:0] rd1, rd2      // 読み出したデータ
);
    logic [31:0] rf[31:0];            // 32 本 × 32 ビット

    // TODO 1：クロックの立ち上がりで、we3 が 1 なら rf[a3] に wd3 を書く
    always_ff @(posedge clk)
    if (we3) rf[a3] <= wd3;
        ;

    // TODO 2：読み出しは組み合わせ回路。ただし x0（アドレス 0）は常に 0 を返す
assign rd1 = (a1 != 0) ? rf[a1] : 32'b0;
assign rd2 = (a2 != 0) ? rf[a2] : 32'b0;
endmodule