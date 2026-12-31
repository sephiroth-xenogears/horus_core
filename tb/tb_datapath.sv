`timescale 1ns/1ps
// tb_datapath: the testbench plays the controller and the memories.
//   For each instruction it sets the switches (the values decided in
//   controller on 12/12), checks the ALU result before the clock,
//   then checks the PC after the clock.
//   Instruction codes come from an encoder; expected values from the meaning.
module tb_datapath;
    logic        clk = 0, reset;
    logic [1:0]  resultsrc, immsrc;
    logic        pcsrc, alusrc, regwrite;
    logic [2:0]  alucontrol;
    logic        zero;
    logic [31:0] pc, instr, aluresult, writedata, readdata;
    int          errors = 0, checks = 0;

    datapath dut(.*);

    always #5 clk = ~clk;

    task automatic expect32(input string name, input logic [31:0] got, input logic [31:0] exp);
        checks++;
        if (got !== exp) begin
            $display("FAIL %-34s : %h (exp %h)", name, got, exp);
            errors++;
        end
    endtask

    // one instruction = one clock
    //   rs = resultsrc, as = alusrc, rw = regwrite, is = immsrc, ac = alucontrol
    //   br = branch (beq), jp = jump (jal)   -> pcsrc = (br & zero) | jp
    task automatic step(input string name, input logic [31:0] ins,
                        input logic [1:0] rs, input logic as, rw, input logic [1:0] is,
                        input logic [2:0] ac, input logic br, jp,
                        input logic [31:0] exp_alu, input logic [31:0] exp_pc_next);
        instr = ins; resultsrc = rs; alusrc = as; regwrite = rw; immsrc = is; alucontrol = ac;
        #1 pcsrc = (br & zero) | jp;
        #1 if (exp_alu !== 32'bx) expect32({name, " : aluresult"}, aluresult, exp_alu);
        @(posedge clk); #1;
        expect32({name, " : pc after clock"}, pc, exp_pc_next);
        @(negedge clk);                 // inputs change at the falling edge
    endtask

    initial begin
        reset = 1; instr = 32'h0; readdata = 32'h0;
        resultsrc = 0; alusrc = 0; regwrite = 0; immsrc = 0; alucontrol = 0; pcsrc = 0;
        #2 expect32("reset : pc = 0", pc, 32'h0);
        @(negedge clk) reset = 0;

        //   name                 code          rs    as rw is     ac      br jp  aluresult     pc next
        step("addi x9, x0, 100",  32'h06400493, 2'b00, 1, 1, 2'b00, 3'b000, 0, 0, 32'd100,      32'd4);

        readdata = 32'h1234_5678;   // dmem returns this for the lw
        step("lw   x6, -4(x9)",   32'hFFC4A303, 2'b01, 1, 1, 2'b00, 3'b000, 0, 0, 32'd96,       32'd8);

        // sw: check also the data that would go to dmem (= x6)
        fork
            step("sw   x6, 8(x9)",    32'h0064A423, 2'b00, 1, 0, 2'b01, 3'b000, 0, 0, 32'd108,      32'd12);
            begin #2 expect32("sw   x6, 8(x9) : writedata = x6", writedata, 32'h1234_5678); end
        join

        step("add  x7, x6, x9",   32'h009303B3, 2'b00, 0, 1, 2'b00, 3'b000, 0, 0, 32'h1234_56DC, 32'd16);
        step("sub  x8, x7, x6",   32'h40638433, 2'b00, 0, 1, 2'b00, 3'b001, 0, 0, 32'd100,      32'd20);

        // beq taken: x8 (100) - x9 (100) = 0  -> zero = 1 -> pc = 20 + 16
        step("beq  x8, x9, +16 (taken)",     32'h00940863, 2'b00, 0, 0, 2'b10, 3'b001, 1, 0, 32'd0, 32'd36);
        // beq not taken: x8 (100) - x7 (!= 100)  -> pc = 36 + 4
        step("beq  x8, x7, +16 (not taken)", 32'h00740863, 2'b00, 0, 0, 2'b10, 3'b001, 1, 0,
             32'd100 - 32'h1234_56DC, 32'd40);

        // jal: x1 = pc + 4 = 44, pc = 40 + 8. aluresult is not used by jal -> not checked (32'bx)
        step("jal  x1, +8",       32'h008000EF, 2'b10, 0, 1, 2'b11, 3'b000, 0, 1, 32'bx,        32'd48);
        step("addi x2, x1, 0 (x1 = 44?)", 32'h00008113, 2'b00, 1, 1, 2'b00, 3'b000, 0, 0, 32'd44, 32'd52);

        // x0 must stay 0 even after a write
        step("addi x0, x0, 5",    32'h00500013, 2'b00, 1, 1, 2'b00, 3'b000, 0, 0, 32'd5,        32'd56);
        step("add  x3, x0, x0 (x0 = 0?)",    32'h000001B3, 2'b00, 0, 1, 2'b00, 3'b000, 0, 0, 32'd0, 32'd60);

        if (errors == 0) $display("ALL PASS (%0d checks)", checks);
        else             $display("%0d FAILED (of %0d checks)", errors, checks);
        $finish;
    end
endmodule