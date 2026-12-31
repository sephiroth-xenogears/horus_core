`timescale 1ns/1ps
// tb_top: run the Harris test program (riscvtest.txt, 21 instructions).
//   The program stores only twice:  mem[96] = 7  (on the way)
//                                   mem[100] = 25 (the last store = success)
//   Any other store, or no success within 100 clocks, is a failure.
module tb_top;
    logic        clk = 0, reset;
    logic [31:0] writedata, dataadr;
    logic        memwrite;
    int          cycles = 0;

    top dut(.*);

    always #5 clk = ~clk;

    initial begin
        reset = 1; #22; reset = 0;
    end

    // watch every store at the falling edge (signals are stable then)
    always @(negedge clk) begin
        if (!reset) cycles++;
        if (memwrite) begin
            $display("  cycle %0d : sw  mem[%0d] = %0d", cycles, dataadr, writedata);
            if (dataadr === 100 && writedata === 25) begin
                $display("ALL PASS : mem[100] = 25 after %0d clocks", cycles);
                $finish;
            end else if (dataadr !== 96) begin
                $display("FAIL : unexpected store (pc = %h)", dut.pc);
                $finish;
            end
        end
        if (cycles > 100) begin
            $display("FAIL : no store to address 100 within 100 clocks (pc = %h, instr = %h)", dut.pc, dut.instr);
            $finish;
        end
    end
endmodule