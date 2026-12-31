`timescale 1ns/1ps
// extend: pick up the immediate bits scattered in the instruction,
//         put them in order, and sign-extend to 32 bits.
//
//   immsrc | type | used by          | immext
//   -------+------+------------------+-----------------------------------------
//   2'b00  |  I   | addi, lw, jalr   | sign x20, imm[11:0]
//   2'b01  |  S   | sw               | sign x20, imm[11:5], imm[4:0]
//   2'b10  |  B   | beq, bne ...     | sign x20, imm[11:1], 0      (imm[12] = sign)
//   2'b11  |  J   | jal              | sign x12, imm[19:1], 0      (imm[20] = sign)
//
//   Rules:
//   - The sign bit is ALWAYS instr[31].
//   - {N{x}} (copy) is used ONLY for the sign part.
//   - Write only the instr[...] side of "imm[A] = instr[B]".
//   - The widths inside { } must add up to 32.
module extend(
    input  logic [31:7] instr,
    input  logic [1:0]  immsrc,
    output logic [31:0] immext
);
    always_comb
        case (immsrc)
            // I: imm[11:0] = instr[31:20]                        20+12 = 32
            2'b00:   immext = {{20{instr[31]}}, instr[31:20]};

            // S: imm[11:5] = instr[31:25], imm[4:0] = instr[11:7] 20+7+5 = 32
            2'b01:   immext = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            // B: imm[12] = instr[31], imm[11] = instr[7],
            //    imm[10:5] = instr[30:25], imm[4:1] = instr[11:8], imm[0] = 0
            //                                                     20+1+6+4+1 = 32
            2'b10:   immext = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};

            // J: imm[20] = instr[31], imm[19:12] = instr[19:12],
            //    imm[11] = instr[20], imm[10:1] = instr[30:21], imm[0] = 0
            //                                                     12+8+1+10+1 = 32
            2'b11:   immext = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};

            default: immext = 32'bx;
        endcase
endmodule