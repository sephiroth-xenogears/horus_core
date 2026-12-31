`timescale 1ns/1ps
module tb_extend;
    logic [31:0] ins;
    logic [1:0]  immsrc;
    logic [31:0] immext;
    int          errors = 0;

    extend dut(.instr(ins[31:7]), .immsrc(immsrc), .immext(immext));

    task automatic check(input string name, input logic [31:0] i,
                         input logic [1:0] src, input logic [31:0] exp);
        ins = i; immsrc = src;
        #1;
        if (immext !== exp) begin
            $display("FAIL %-18s instr=%h : immext=%h (exp %h)", name, i, immext, exp);
            errors++;
        end
    endtask

    initial begin
        // I-type
        check("addi x2,x0,5", 32'h00500113, 2'b00, 32'h00000005);
        check("addi x7,x3,-9", 32'hFF718393, 2'b00, 32'hFFFFFFF7);
        check("addi x1,x0,2047", 32'h7FF00093, 2'b00, 32'h000007FF);
        check("addi x1,x0,-2048", 32'h80000093, 2'b00, 32'hFFFFF800);
        // S-type
        check("sw x7,84(x3)", 32'h0471AA23, 2'b01, 32'h00000054);
        check("sw x2,-4(x1)", 32'hFE20AE23, 2'b01, 32'hFFFFFFFC);
        check("sw x2,-2048(x1)", 32'h8020A023, 2'b01, 32'hFFFFF800);
        // B-type
        check("beq x5,x7,+16", 32'h00728863, 2'b10, 32'h00000010);
        check("bne x1,x2,-4", 32'hFE209EE3, 2'b10, 32'hFFFFFFFC);
        check("beq x0,x0,+4094", 32'h7E000FE3, 2'b10, 32'h00000FFE);
        check("beq x0,x0,-4096", 32'h80000063, 2'b10, 32'hFFFFF000);
        // J-type
        check("jal x1,+8", 32'h008000EF, 2'b11, 32'h00000008);
        check("jal x0,-20", 32'hFEDFF06F, 2'b11, 32'hFFFFFFEC);
        check("jal x0,+1048574", 32'h7FFFF06F, 2'b11, 32'h000FFFFE);
        check("jal x0,-1048576", 32'h8000006F, 2'b11, 32'hFFF00000);

        if (errors == 0) $display("ALL PASS (15 checks)");
        else             $display("%0d FAILED", errors);
        $finish;
    end
endmodule