// =====================================================================
// LAB 1 - EXPERIMENT 5: 2:1 MULTIPLEXER (3 modelling styles)
// Top-level entity in Quartus: lab1_ex5
// All modules use the same port order: (i0, i1, sel, y)
// =====================================================================

// ---------------- Dataflow ----------------
module mux21_data_flow (i0, i1, sel, y);
    input i0, i1, sel;
    output y;
    assign y = (i0 & ~sel) | (i1 & sel);
endmodule

// ---------------- Behavior ----------------
module mux21_Behavioural (i0, i1, sel, y);
    input i0, i1, sel;
    output reg y;
    always @(*) begin
        if (sel == 1'b0) y = i0;
        else             y = i1;     // if/else avoids an unwanted latch
    end
endmodule

// ---------------- Structural ----------------
module mux21_structural (i0, i1, sel, y);
    input i0, i1, sel;
    output y;
    wire net1, net2, net3;
    not g1 (net1, sel);
    and g2 (net2, i1, sel);
    and g3 (net3, i0, net1);
    or  g4 (y, net3, net2);
endmodule
