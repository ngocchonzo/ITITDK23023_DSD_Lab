// A4 - Range Detector with NAND-NAND Logic
// z1 = 1 when 3 < N <= 8 or 10 <= N < 15
// N = x1 x2 x3 x4 (x1 = MSB)
// z1 = x1'x2 + x2x3' + x1x4' + x1x2'x3
`timescale 1ns/1ps

module range_detect (
    input x1, x2, x3, x4,
    output z1
);
    wire x1n, x2n, x3n, x4n;
    wire t1, t2, t3, t4;

    // Inverters using NAND gates
    nand g1 (x1n, x1, x1);
    nand g2 (x2n, x2, x2);
    nand g3 (x3n, x3, x3);
    nand g4 (x4n, x4, x4);

    // Complemented product terms
    nand g5 (t1, x1n, x2);
    nand g6 (t2, x2, x3n);
    nand g7 (t3, x1, x4n);
    nand g8 (t4, x1, x2n, x3);

    // Final NAND implements the OR of product terms
    nand g9 (z1, t1, t2, t3, t4);

endmodule
