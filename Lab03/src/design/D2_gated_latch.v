// D2 - Gated (clocked) SR latch and gated D latch (level sensitive: transparent while en = 1)
`timescale 1ns/1ps
//      uses sr_latch_nand (D1)
module gated_sr_latch (input s, r, en, output q, qn);
    wire sn, rn;

    nand #1 g1 (sn, s, en);
    nand #1 g2 (rn, r, en);
    sr_latch_nand l1(.sn(sn),.rn(rn),.q(q),.qn(qn));

endmodule

module d_latch_gl (input d, en, output q, qn);
    wire dn, sn, rn;

    not g0 (dn, d);
    nand #1 g1 (sn, d, en);
    nand #1 g2 (rn, dn, en);
    sr_latch_nand l1(.sn(sn),.rn(rn),.q(q),.qn(qn));

endmodule
