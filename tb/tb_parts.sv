`timescale 1ns/1ps
module tb_parts;
    logic        clk = 0, reset;
    logic [31:0] d, q;
    logic [31:0] a0, a1, a2, y2, y3;
    logic        s2;
    logic [1:0]  s3;
    int          errors = 0;

    flopr #(32) pcreg(.clk(clk), .reset(reset), .d(d), .q(q));
    mux2  #(32) m2(.d0(a0), .d1(a1), .s(s2), .y(y2));
    mux3  #(32) m3(.d0(a0), .d1(a1), .d2(a2), .s(s3), .y(y3));

    always #5 clk = ~clk;

    task automatic expect32(input string name, input logic [31:0] got, input logic [31:0] exp);
        if (got !== exp) begin
            $display("FAIL %-28s : %h (exp %h)", name, got, exp);
            errors++;
        end
    endtask

    initial begin
        // flopr
        reset = 1; d = 32'h1234_5678; #1;
        expect32("flopr: reset -> 0", q, 32'h0);
        @(posedge clk); #1;
        expect32("flopr: clock while reset -> 0", q, 32'h0);
        @(negedge clk); reset = 0;
        @(posedge clk); #1;
        expect32("flopr: takes d on clock", q, 32'h1234_5678);
        d = 32'hCAFE_0004; #1;
        expect32("flopr: holds until next clock", q, 32'h1234_5678);
        @(posedge clk); #1;
        expect32("flopr: next clock", q, 32'hCAFE_0004);
        #2 reset = 1; #1;
        expect32("flopr: reset at any time", q, 32'h0);
        reset = 0;

        // mux2
        a0 = 32'h0000_00A0; a1 = 32'h0000_00A1; a2 = 32'h0000_00A2;
        s2 = 0; #1; expect32("mux2: s=0 -> d0", y2, a0);
        s2 = 1; #1; expect32("mux2: s=1 -> d1", y2, a1);

        // mux3
        s3 = 2'b00; #1; expect32("mux3: s=00 -> d0", y3, a0);
        s3 = 2'b01; #1; expect32("mux3: s=01 -> d1", y3, a1);
        s3 = 2'b10; #1; expect32("mux3: s=10 -> d2", y3, a2);

        if (errors == 0) $display("ALL PASS (11 checks)");
        else             $display("%0d FAILED", errors);
        $finish;
    end
endmodule