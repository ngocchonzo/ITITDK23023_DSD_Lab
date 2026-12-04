`timescale 1ns/1ps
// Testbench - Experiment 4: 4-bit ripple carry adder (exhaustive: 512 cases)
module tb_ripple_adder;
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] s_st, s_df, s_bh;
    wire       c_st, c_df, c_bh;
    reg  [4:0] expected;
    integer i, errors;

    four_bit_adder_STRU U_ST (.cin(cin), .a(a), .b(b), .s(s_st), .cout(c_st));
    Four_bit_Adder_DF   U_DF (.A(a), .B(b), .Cin(cin), .Sum(s_df), .Cout(c_df));
    Four_bit_Adder_BH   U_BH (.A(a), .B(b), .Cin(cin), .Sum(s_bh), .Cout(c_bh));

    initial begin
        errors = 0;
        for (i = 0; i < 512; i = i + 1) begin
            a   = i[3:0];
            b   = i[7:4];
            cin = i[8];
            #10;
            expected = a + b + cin;
            if ({c_st, s_st} !== expected || {c_df, s_df} !== expected ||
                {c_bh, s_bh} !== expected) begin
                errors = errors + 1;
                $display("ERROR: a=%0d b=%0d cin=%b -> ST=%b DF=%b BH=%b expected=%b",
                         a, b, cin, {c_st, s_st}, {c_df, s_df}, {c_bh, s_bh}, expected);
            end
        end
        if (errors == 0) $display("ALL 512 TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $stop;
    end
endmodule
