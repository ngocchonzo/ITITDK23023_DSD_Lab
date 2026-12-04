// =====================================================================
// LAB 1 - EXPERIMENT 3: FULL ADDER (dataflow, 3 behavior styles, structural)
// Top-level entity in Quartus: lab1_ex3
// All modules use the same port order: (a, b, cin, s, cout)
// =====================================================================

// ---------------- Dataflow ----------------
module full_adder_DF (input a, b, cin, output s, cout);
    assign s    = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);
endmodule

// ---------------- Behavior using case ----------------
module full_adder_BH_case (input a, b, cin, output reg s, cout);
    always @(*) begin
        case ({a, b, cin})
            3'b000: begin s = 0; cout = 0; end
            3'b001: begin s = 1; cout = 0; end
            3'b010: begin s = 1; cout = 0; end
            3'b011: begin s = 0; cout = 1; end
            3'b100: begin s = 1; cout = 0; end
            3'b101: begin s = 0; cout = 1; end
            3'b110: begin s = 0; cout = 1; end
            3'b111: begin s = 1; cout = 1; end
        endcase
    end
endmodule

// ---------------- Behavior using if / else ----------------
module full_adder_BH_if (input a, b, cin, output reg s, cout);
    always @(*) begin
        if      (a==0 && b==0 && cin==0) begin s = 0; cout = 0; end
        else if (a==0 && b==0 && cin==1) begin s = 1; cout = 0; end
        else if (a==0 && b==1 && cin==0) begin s = 1; cout = 0; end
        else if (a==0 && b==1 && cin==1) begin s = 0; cout = 1; end
        else if (a==1 && b==0 && cin==0) begin s = 1; cout = 0; end
        else if (a==1 && b==0 && cin==1) begin s = 0; cout = 1; end
        else if (a==1 && b==1 && cin==0) begin s = 0; cout = 1; end
        else                             begin s = 1; cout = 1; end // a=b=cin=1
    end
endmodule

// ---------------- Behavior using expressions ----------------
module full_adder_BH (input a, b, cin, output reg s, cout);
    always @(*) begin
        s    = a ^ b ^ cin;
        cout = (a & b) | (b & cin) | (cin & a);
    end
endmodule

// ---------------- Gate-level (structural) ----------------
module full_adder_STRU (input a, b, cin, output s, cout);
    wire x, y, z;
    xor g1 (x, a, b);
    xor g2 (s, x, cin);
    and g3 (y, x, cin);
    and g4 (z, a, b);
    or  g5 (cout, z, y);     // carry = (a&b) | ((a^b)&cin)
endmodule
