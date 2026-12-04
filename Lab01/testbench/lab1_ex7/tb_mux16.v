`timescale 1ns/1ps
// Testbench - Experiment 7: 16:1 multiplexer built from five 4:1 multiplexers
module tb_mux16;
    reg  [15:0] d;
    reg  [3:0]  s;
    wire        y;
    reg         expected;
    integer k, j, errors;

    mux16_structural DUT (.d(d), .s(s), .y(y));

    initial begin
        errors = 0;
        // walking-one data pattern and its complement, for every select value
        for (k = 0; k < 16; k = k + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                s = j[3:0];

                d = 16'h0001 << k;
                #5;
                expected = d[s];
                if (y !== expected) begin
                    errors = errors + 1;
                    $display("ERROR: d=%b s=%0d y=%b expected=%b", d, s, y, expected);
                end

                d = ~(16'h0001 << k);
                #5;
                expected = d[s];
                if (y !== expected) begin
                    errors = errors + 1;
                    $display("ERROR: d=%b s=%0d y=%b expected=%b", d, s, y, expected);
                end
            end
        end
        // a fixed pattern, to get a readable waveform for the report
        d = 16'hA5C3;
        for (j = 0; j < 16; j = j + 1) begin
            s = j[3:0];
            #10;
        end
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $stop;
    end
endmodule
