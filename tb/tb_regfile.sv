`timescale 1ns/1ps
module tb_regfile;
    logic        clk = 0, we3;
    logic [4:0]  a1, a2, a3;
    logic [31:0] wd3, rd1, rd2;
    int errors = 0;

    regfile dut(.*);
    always #5 clk = ~clk;

    task automatic write(input logic [4:0] addr, input logic [31:0] data);
        @(negedge clk); we3 = 1; a3 = addr; wd3 = data;
        @(negedge clk); we3 = 0;
    endtask

    task automatic expect_rd1(input logic [4:0] addr, input logic [31:0] exp, input string name);
        a1 = addr; #1;
        if (rd1 !== exp) begin
            $display("NG %-20s x%0d = %h (exp %h)", name, addr, rd1, exp); errors++;
        end else
            $display("OK %s", name);
    endtask

    initial begin
        we3 = 0; a1 = 0; a2 = 0; a3 = 0; wd3 = 0;
        write(5'd5, 32'hDEADBEEF);
        expect_rd1(5'd5, 32'hDEADBEEF, "write/read x5");
        write(5'd0, 32'h12345678);
        expect_rd1(5'd0, 32'h00000000, "x0 stays zero");
        write(5'd31, 32'hCAFEF00D);
        expect_rd1(5'd31, 32'hCAFEF00D, "write/read x31");
        expect_rd1(5'd5, 32'hDEADBEEF, "x5 unchanged");

        if (errors == 0) $display("ALL PASS");
        else             $display("%0d ERROR(S)", errors);
        $finish;
    end
endmodule