// B8 - 4-bit magnitude comparator (extension of book Example 3.4, Equation 3.2)
`timescale 1ns/1ps
//      e_i = (a_i ^ b_i)'  (bit i equal)
//      lt = a3'b3 + e3 a2'b2 + e3 e2 a1'b1 + e3 e2 e1 a0'b0
//      eq = e3 e2 e1 e0
//      gt = a3 b3' + e3 a2 b2' + e3 e2 a1 b1' + e3 e2 e1 a0 b0'
module cmp4_gl (input [3:0] a, b, output lt, eq, gt);
    wire [3:0] e, an, bn;
    wire l3, l2, l1, l0, g3, g2, g1, g0;

    xnor eq0 (e[0], a[0], b[0]);
    not an0 (an[0], a[0]);
    not bn0 (bn[0], b[0]);
    xnor eq1 (e[1], a[1], b[1]);
    not an1 (an[1], a[1]);
    not bn1 (bn[1], b[1]);
    xnor eq2 (e[2], a[2], b[2]);
    not an2 (an[2], a[2]);
    not bn2 (bn[2], b[2]);
    xnor eq3 (e[3], a[3], b[3]);
    not an3 (an[3], a[3]);
    not bn3 (bn[3], b[3]);
    and gl0 (l0, e[3], e[2], e[1], an[0], b[0]);
    and gg0 (g0, e[3], e[2], e[1], a[0], bn[0]);

    and gl1 (l1, e[3], e[2], an[1], b[1]);
    and gg1 (g1, e[3], e[2], a[1], bn[1]);

    and gl2 (l2, e[3], an[2], b[2]);
    and gg2 (g2, e[3], a[2], bn[2]);

    and gl3 (l3, an[3], b[3]);
    and gg3 (g3, a[3], bn[3]);

endmodule
