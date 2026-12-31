`timescale 1ns/1ps
module tb_controller;
    logic [31:0] ins;
    logic        zero;
    logic [1:0]  resultsrc, immsrc;
    logic        memwrite, pcsrc, alusrc, regwrite, jump;
    logic [2:0]  alucontrol;
    int          errors = 0;

    controller dut(.op(ins[6:0]), .funct3(ins[14:12]), .funct7b5(ins[30]),
                   .zero(zero), .resultsrc(resultsrc), .memwrite(memwrite),
                   .pcsrc(pcsrc), .alusrc(alusrc), .regwrite(regwrite),
                   .jump(jump), .immsrc(immsrc), .alucontrol(alucontrol));

    // exp = {regwrite, immsrc, alusrc, memwrite, resultsrc, jump, pcsrc, alucontrol}
    task automatic check(input string name, input logic [31:0] i,
                         input logic z, input logic [11:0] exp);
        logic [11:0] got;
        ins = i; zero = z;
        #1;
        got = {regwrite, immsrc, alusrc, memwrite, resultsrc, jump, pcsrc, alucontrol};
        if (got !== exp) begin
            $display("FAIL %-16s", name);
            $display("        regwrite immsrc alusrc memwrite resultsrc jump pcsrc alucontrol");
            $display("   got  %b        %b     %b      %b        %b        %b    %b     %b",
                     got[11], got[10:9], got[8], got[7], got[6:5], got[4], got[3], got[2:0]);
            $display("   exp  %b        %b     %b      %b        %b        %b    %b     %b",
                     exp[11], exp[10:9], exp[8], exp[7], exp[6:5], exp[4], exp[3], exp[2:0]);
            errors++;
        end
    endtask

    initial begin
        check("lw x6,-4(x9)", 32'hFFC4A303, 1'b0, {1'b1, 2'd0, 1'b1, 1'b0, 2'd1, 1'b0, 1'b0, 3'd0});
        check("sw x6,8(x9)", 32'h0064A423, 1'b0, {1'b0, 2'd1, 1'b1, 1'b1, 2'd0, 1'b0, 1'b0, 3'd0});
        check("add x4,x5,x6", 32'h00628233, 1'b0, {1'b1, 2'd0, 1'b0, 1'b0, 2'd0, 1'b0, 1'b0, 3'd0});
        check("sub x4,x5,x6", 32'h40628233, 1'b0, {1'b1, 2'd0, 1'b0, 1'b0, 2'd0, 1'b0, 1'b0, 3'd1});
        check("and x4,x5,x6", 32'h0062F233, 1'b0, {1'b1, 2'd0, 1'b0, 1'b0, 2'd0, 1'b0, 1'b0, 3'd2});
        check("or x4,x5,x6", 32'h0062E233, 1'b0, {1'b1, 2'd0, 1'b0, 1'b0, 2'd0, 1'b0, 1'b0, 3'd3});
        check("slt x4,x5,x6", 32'h0062A233, 1'b0, {1'b1, 2'd0, 1'b0, 1'b0, 2'd0, 1'b0, 1'b0, 3'd5});
        check("addi x2,x0,5", 32'h00500113, 1'b0, {1'b1, 2'd0, 1'b1, 1'b0, 2'd0, 1'b0, 1'b0, 3'd0});
        check("addi x1,x0,-1", 32'hFFF00093, 1'b0, {1'b1, 2'd0, 1'b1, 1'b0, 2'd0, 1'b0, 1'b0, 3'd0});
        check("andi x1,x2,7", 32'h00717093, 1'b0, {1'b1, 2'd0, 1'b1, 1'b0, 2'd0, 1'b0, 1'b0, 3'd2});
        check("ori x1,x2,7", 32'h00716093, 1'b0, {1'b1, 2'd0, 1'b1, 1'b0, 2'd0, 1'b0, 1'b0, 3'd3});
        check("slti x1,x2,7", 32'h00712093, 1'b0, {1'b1, 2'd0, 1'b1, 1'b0, 2'd0, 1'b0, 1'b0, 3'd5});
        check("beq (not taken)", 32'h00728863, 1'b0, {1'b0, 2'd2, 1'b0, 1'b0, 2'd0, 1'b0, 1'b0, 3'd1});
        check("beq (taken)", 32'h00728863, 1'b1, {1'b0, 2'd2, 1'b0, 1'b0, 2'd0, 1'b0, 1'b1, 3'd1});
        check("jal x1,+8", 32'h008000EF, 1'b0, {1'b1, 2'd3, 1'b0, 1'b0, 2'd2, 1'b1, 1'b1, 3'd0});

        if (errors == 0) $display("ALL PASS (15 checks)");
        else             $display("%0d FAILED", errors);
        $finish;
    end
endmodule