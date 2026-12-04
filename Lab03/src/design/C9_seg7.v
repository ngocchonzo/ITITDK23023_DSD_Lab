// C9 - BCD to 7-segment decoder for the DE2-115 HEX displays (segments are ACTIVE LOW: 0 = on)
`timescale 1ns/1ps
//      inputs A B C D (A = MSB), valid codes 0 - 9 (10 - 15 are don't-cares)
//      active-high minimized equations (book Example 3.10 derives segment a):
//      a = A + C + BD + B'D'        b = B' + C'D' + CD          c = B + C' + D
//      d = A + B'D' + B'C + CD' + BC'D                          e = B'D' + CD'
//      f = A + C'D' + BC' + BD'     g = A + B'C + BC' + CD'
//      hex[0] = segment a ... hex[6] = segment g ; hex[i] = NOT(segment)
module seg7_gl (input [3:0] bcd, output [6:0] hex);
    wire A = bcd[3], B = bcd[2], C = bcd[1], D = bcd[0];
    wire An, Bn, Cn, Dn;
    wire sa, sb, sc, sd, se, sf, sg;
    wire a1, a2, b1, b2, d1, d2, d3, d4, e1, e2, f1, f2, f3, g1, g2, g3;

    not iA (An, A);
    not iB (Bn, B);
    not iC (Cn, C);
    not iD (Dn, D);
    and aa1 (a1, B, D);
    and aa2 (a2, Bn, Dn);
    or ga (sa, A, C, a1, a2);
    and bb1 (b1, Cn, Dn);
    and bb2 (b2, C, D);
    or gb (sb, Bn, b1, b2);
    or gc (sc, B, Cn, D);
    and dd1 (d1, Bn, Dn);
    and dd2 (d2, Bn, C);
    and dd3 (d3, C, Dn);
    and dd4 (d4, B, Cn, D);
    or gd (sd, A, d1, d2, d3, d4);
    and ee1 (e1, Bn, Dn);
    and ee2 (e2, C, Dn);
    or ge (se, e1, e2);
    and ff1 (f1, Cn, Dn);
    and ff2 (f2, B, Cn);
    and ff3 (f3, B, Dn);
    or gf (sf, A, f1, f2, f3);
    and gg1 (g1, Bn, C);
    and gg2 (g2, B, Cn);
    and gg3 (g3, C, Dn);
    or gg (sg, A, g1, g2, g3);
    not out0 (hex[0], sa);
    not out1 (hex[1], sb);
    not out2 (hex[2], sc);
    not out3 (hex[3], sd);
    not out4 (hex[4], se);
    not out5 (hex[5], sf);
    not out6 (hex[6], sg);

endmodule
