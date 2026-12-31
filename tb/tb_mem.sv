`timescale 1ns/1ps
module tb_mem;
    // imem
    logic [31:0] iaddr, idata;
    // dmem
    logic        clk = 0;
    logic        en;
    logic [3:0]  we;
    logic [31:0] daddr, wdata, rdata;
    int          errors = 0;

    imem #(.INIT("riscvtest.txt")) im(.addr(iaddr), .rdata(idata));
    dmem dm(.clk(clk), .en(en), .we(we), .addr(daddr), .wdata(wdata), .rdata(rdata));

    always #5 clk = ~clk;

    task automatic check_imem(input logic [31:0] a, input logic [31:0] exp, input string name);
        iaddr = a; #1;
        if (idata !== exp) begin
            $display("FAIL imem %-22s addr=%h : %h (exp %h)", name, a, idata, exp);
            errors++;
        end
    endtask

    task automatic write(input logic e, input logic [3:0] w, input logic [31:0] a, input logic [31:0] d);
        @(negedge clk); en = e; we = w; daddr = a; wdata = d;
        @(negedge clk); en = 0; we = 0;
    endtask

    task automatic check_dmem(input logic [31:0] a, input logic [31:0] exp, input string name);
        daddr = a; #1;
        if (rdata !== exp) begin
            $display("FAIL dmem %-22s addr=%h : %h (exp %h)", name, a, rdata, exp);
            errors++;
        end
    endtask

    initial begin
        en = 0; we = 0; daddr = 0; wdata = 0;

        // imem: Harris test program
        check_imem(32'h00, 32'h00500113, "addi x2,x0,5");
        check_imem(32'h04, 32'h00C00193, "addi x3,x0,12");
        check_imem(32'h34, 32'h0471AA23, "sw x7,84(x3)");
        check_imem(32'h40, 32'h008001EF, "jal x3,end");
        check_imem(32'h50, 32'h00210063, "done: beq x2,x2,done");

        // dmem: word write / read
        write(1, 4'b1111, 32'h60, 32'h1234_5678);
        check_dmem(32'h60, 32'h1234_5678, "sw then lw");
        write(1, 4'b1111, 32'h64, 32'hCAFE_BABE);
        check_dmem(32'h64, 32'hCAFE_BABE, "next word");
        check_dmem(32'h60, 32'h1234_5678, "first word unchanged");

        // dmem: only one byte lane
        write(1, 4'b0010, 32'h60, 32'hFFFF_AAFF);
        check_dmem(32'h60, 32'h1234_AA78, "byte 1 only");
        write(1, 4'b1000, 32'h60, 32'hEEFF_FFFF);
        check_dmem(32'h60, 32'hEE34_AA78, "byte 3 only");

        // dmem: en = 0 must not write
        write(0, 4'b1111, 32'h60, 32'h0000_0000);
        check_dmem(32'h60, 32'hEE34_AA78, "en=0 no write");

        if (errors == 0) $display("ALL PASS (11 checks)");
        else             $display("%0d FAILED", errors);
        $finish;
    end
endmodule