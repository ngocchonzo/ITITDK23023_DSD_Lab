// =====================================================================
// LAB 1 - EXPERIMENT 4: 4-BIT RIPPLE CARRY ADDER
// Top-level entity in Quartus: lab1_ex4
// =====================================================================

// ---------------- 1-bit full adder (structural) ----------------
module full_adder_STRU (input a, b, cin, output s, cout);
    wire x, y, z;
    xor g1 (x, a, b);
    xor g2 (s, x, cin);
    and g3 (y, x, cin);
    and g4 (z, a, b);
    or  g5 (cout, z, y);
endmodule

// ---------------- Structural 4-bit adder ----------------
module four_bit_adder_STRU (cin, a, b, s, cout);
    input  [3:0] a, b;
    input        cin;
    output [3:0] s;
    output       cout;
    wire   [2:0] w_carry;

    full_adder_STRU C1 (a[0], b[0], cin,        s[0], w_carry[0]);
    full_adder_STRU C2 (a[1], b[1], w_carry[0], s[1], w_carry[1]);
    full_adder_STRU C3 (a[2], b[2], w_carry[1], s[2], w_carry[2]);
    full_adder_STRU C4 (a[3], b[3], w_carry[2], s[3], cout);
endmodule

// ---------------- Dataflow 4-bit adder ----------------
module Four_bit_Adder_DF (A, B, Cin, Sum, Cout);
    input  [3:0] A, B;
    input        Cin;
    output [3:0] Sum;
    output       Cout;
    wire   [4:0] temp;

    assign temp = A + B + Cin;
    assign Sum  = temp[3:0];
    assign Cout = temp[4];
endmodule

// ---------------- Behavior 4-bit adder ----------------
module Four_bit_Adder_BH (A, B, Cin, Sum, Cout);
    input  [3:0] A, B;
    input        Cin;
    output reg [3:0] Sum;
    output reg       Cout;

    always @(*) begin
        {Cout, Sum} = A + B + Cin;
    end
endmodule
