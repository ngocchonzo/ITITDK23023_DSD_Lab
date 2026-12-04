`timescale 1ns/1ps
// Testbench - Experiment 3: full adder (all 5 descriptions)
module tb_full_adder;
    reg a, b, cin;
    wire s_df, c_df, s_bc, c_bc, s_bi, c_bi, s_be, c_be, s_st, c_st;
    reg  [1:0] expected;     // {cout, sum}
    integer i, errors;

    full_adder_DF      U_DF (a, b, cin, s_df, c_df);
    full_adder_BH_case U_BC (a, b, cin, s_bc, c_bc);
    full_adder_BH_if   U_BI (a, b, cin, s_bi, c_bi);
    full_adder_BH      U_BE (a, b, cin, s_be, c_be);
    full_adder_STRU    U_ST (a, b, cin, s_st, c_st);

    initial begin
        errors = 0;
        $display("a b cin | sum cout");
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, cin} = i[2:0];
            #10;
            expected = a + b + cin;
            $display("%b %b  %b  |  %b    %b", a, b, cin, s_df, c_df);
            if ({c_df, s_df} !== expected || {c_bc, s_bc} !== expected ||
                {c_bi, s_bi} !== expected || {c_be, s_be} !== expected ||
                {c_st, s_st} !== expected) begin
                errors = errors + 1;
                $display("  ERROR at a=%b b=%b cin=%b", a, b, cin);
            end
        end
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $stop;
    end
endmodule
