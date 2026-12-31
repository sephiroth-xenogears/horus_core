`timescale 1ns/1ps
module tb_alu;
    logic [31:0] a, b, result;
    logic [2:0]  ctrl;
    logic        zero;
    int errors = 0;

    alu dut(.a(a), .b(b), .alucontrol(ctrl), .result(result), .zero(zero));

    task automatic check(input logic [2:0] c, input logic [31:0] x, y,
                         input logic [31:0] exp_r, input logic exp_z, input string name);
        ctrl = c; a = x; b = y; #1;
        if (result !== exp_r || zero !== exp_z) begin
            $display("NG %-14s a=%h b=%h result=%h (exp %h) zero=%b (exp %b)",
                     name, x, y, result, exp_r, zero, exp_z);
            errors++;
        end else
            $display("OK %s", name);
    endtask

    initial begin
        check(3'b000, 32'd3,        32'd5,        32'd8,        1'b0, "add");
        check(3'b001, 32'd5,        32'd5,        32'd0,        1'b1, "sub (zero)");
        check(3'b001, 32'd3,        32'd5,        32'hFFFFFFFE, 1'b0, "sub (negative)");
        check(3'b010, 32'h0000F0F0, 32'h0000FF00, 32'h0000F000, 1'b0, "and");
        check(3'b011, 32'h0000F0F0, 32'h00000F0F, 32'h0000FFFF, 1'b0, "or");
        check(3'b101, 32'hFFFFFFFF, 32'd1,        32'd1,        1'b0, "slt (-1 < 1)");
        check(3'b101, 32'h7FFFFFFF, 32'h80000000, 32'd0, 1'b1, "slt (overflow)");

        if (errors == 0) $display("ALL PASS");
        else             $display("%0d ERROR(S)", errors);
        $finish;
    end
endmodule