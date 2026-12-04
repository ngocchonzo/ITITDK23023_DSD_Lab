`timescale 1ns/1ps
// Testbench - Experiment 2: half adder (dataflow, behavior, structural)
module tb_half_adder;
    reg a, b;
    wire s_df, c_df, s_bh, c_bh, s_st, c_st;
    reg  [1:0] expected;     // {carry, sum}
    integer i, errors;

    half_adder_dataflow   U_DF (a, b, s_df, c_df);
    half_adder_behavior   U_BH (a, b, s_bh, c_bh);
    half_adder_structural U_ST (a, b, s_st, c_st);

    initial begin
        errors = 0;
        $display("a b | sum carry");
        for (i = 0; i < 4; i = i + 1) begin
            {a, b} = i[1:0];
            #10;
            expected = a + b;
            $display("%b %b |  %b    %b", a, b, s_df, c_df);
            if ({c_df, s_df} !== expected || {c_bh, s_bh} !== expected ||
                {c_st, s_st} !== expected) begin
                errors = errors + 1;
                $display("  ERROR at a=%b b=%b", a, b);
            end
        end
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $stop;
    end
endmodule
