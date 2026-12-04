// =====================================================================
// LAB 1 - EXPERIMENT 2: HALF ADDER (3 modelling styles)
// Top-level entity in Quartus: lab1_ex2
// All three modules use the same port order: (a, b, s, Cout)
// =====================================================================

// ---------------- Dataflow ----------------
module half_adder_dataflow (input a, b, output s, Cout);
    assign s    = a ^ b;
    assign Cout = a & b;
endmodule

// ---------------- Behavior ----------------
module half_adder_behavior (input a, b, output reg s, Cout);
    always @(*) begin
        s    = a ^ b;
        Cout = a & b;
    end
endmodule

// ---------------- Gate-level (structural) ----------------
module half_adder_structural (input a, b, output s, Cout);
    xor G1 (s,    a, b);
    and G2 (Cout, a, b);
endmodule
