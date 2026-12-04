`timescale 1ns/1ps
// Testbench - Experiment 6: 4:1 multiplexer (exhaustive: 64 cases)
module tb_mux41;
    reg  [3:0] in;
    reg  [1:0] s;
    wire y_st, y_df, y_b1, y_b2;
    reg  expected;
    integer i, errors;

    mux41_structural U_ST (in[0], in[1], in[2], in[3], s[0], s[1], y_st);
    mux41_df         U_DF (in[0], in[1], in[2], in[3], s[0], s[1], y_df);
    mux41beh_v1      U_B1 (.in(in), .s(s), .y(y_b1));
    mux41beh_v2      U_B2 (.in(in), .s(s), .y(y_b2));

    initial begin
        errors = 0;
        for (i = 0; i < 64; i = i + 1) begin
            {s, in} = i[5:0];
            #10;
            expected = in[s];
            if (y_st !== expected || y_df !== expected ||
                y_b1 !== expected || y_b2 !== expected) begin
                errors = errors + 1;
                $display("ERROR: s=%b in=%b -> ST=%b DF=%b B1=%b B2=%b expected=%b",
                         s, in, y_st, y_df, y_b1, y_b2, expected);
            end
        end
        if (errors == 0) $display("ALL 64 TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $stop;
    end
endmodule
