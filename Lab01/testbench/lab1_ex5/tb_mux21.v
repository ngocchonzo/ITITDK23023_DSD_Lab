`timescale 1ns/1ps
// Testbench - Experiment 5: 2:1 multiplexer
module tb_mux21;
    reg i0, i1, sel;
    wire y_df, y_bh, y_st;
    reg  expected;
    integer i, errors;

    mux21_data_flow  U_DF (i0, i1, sel, y_df);
    mux21_Behavioural U_BH (i0, i1, sel, y_bh);
    mux21_structural U_ST (i0, i1, sel, y_st);

    initial begin
        errors = 0;
        $display("sel i1 i0 | y");
        for (i = 0; i < 8; i = i + 1) begin
            {sel, i1, i0} = i[2:0];
            #10;
            expected = sel ? i1 : i0;
            $display(" %b   %b  %b | %b", sel, i1, i0, y_df);
            if (y_df !== expected || y_bh !== expected || y_st !== expected) begin
                errors = errors + 1;
                $display("  ERROR: DF=%b BH=%b ST=%b expected=%b", y_df, y_bh, y_st, expected);
            end
        end
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $stop;
    end
endmodule
