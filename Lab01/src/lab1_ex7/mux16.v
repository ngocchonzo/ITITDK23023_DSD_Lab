// =====================================================================
// LAB 1 - EXPERIMENT 7: 16:1 MULTIPLEXER from five 4:1 MULTIPLEXERS
// Top-level entity in Quartus: lab1_ex7
// =====================================================================

// ---------------- 4:1 mux building block (dataflow) ----------------
// index = {s1, s0}: 00 -> i0, 01 -> i1, 10 -> i2, 11 -> i3
module mux41_df (i0, i1, i2, i3, s0, s1, y);
    input i0, i1, i2, i3, s0, s1;
    output y;
    assign y = (i0 & ~s1 & ~s0) | (i1 & ~s1 & s0) |
               (i2 &  s1 & ~s0) | (i3 &  s1 & s0);
endmodule

// ---------------- 16:1 mux (structural) ----------------
// d[15:0] data inputs, s[3:0] select, y output.  y = d[s]
module mux16_structural (d, s, y);
    input  [15:0] d;
    input  [3:0]  s;
    output        y;
    wire   [3:0]  m;

    // first stage: S1,S0 choose inside each group of four
    mux41_df M0 (d[0],  d[1],  d[2],  d[3],  s[0], s[1], m[0]);
    mux41_df M1 (d[4],  d[5],  d[6],  d[7],  s[0], s[1], m[1]);
    mux41_df M2 (d[8],  d[9],  d[10], d[11], s[0], s[1], m[2]);
    mux41_df M3 (d[12], d[13], d[14], d[15], s[0], s[1], m[3]);

    // second stage: S3,S2 choose which group
    mux41_df M4 (m[0], m[1], m[2], m[3], s[2], s[3], y);
endmodule
