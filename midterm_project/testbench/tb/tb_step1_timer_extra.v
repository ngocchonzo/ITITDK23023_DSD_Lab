`timescale 1ns/1ps
// Additional black-box timer checks. Expected values use elapsed clock counts,
// rather than the DUT's internal prescaler or shot registers.
module tb_step1_timer_extra;
    reg clk = 0;
    always #10 clk = ~clk;
    reg rst_n = 0, en = 0, oneshot = 0, clear = 0;
    reg [15:0] psc = 0;
    reg [31:0] load = 0, cmp = 0;
    wire [31:0] count;
    wire ovf, match, stop, tout;
    integer errors = 0, checks = 0, seed = 2603;
    integer n, p, l, c, s, k, ticks, wraps, expected_count;
    reg expected_ovf, expected_match;
    reg [31:0] held_count;
    reg held_tout;

    timer32 dut (.clk(clk), .rst_n(rst_n), .en(en), .oneshot(oneshot),
        .clear(clear), .psc(psc), .load(load), .cmp(cmp),
        .count(count), .ovf(ovf), .match(match), .stop(stop), .tout(tout));

    task check;
        input condition;
        input [639:0] label;
        begin
            checks = checks + 1;
            if (condition !== 1'b1) begin
                errors = errors + 1;
                $display("FAIL extra: %0s at %0t", label, $time);
            end
        end
    endtask

    task reset_timer;
        begin
            @(negedge clk);
            rst_n = 0; en = 0; clear = 0;
            #1;
            check(count === 0 && ovf === 0 && match === 0 && stop === 0 && tout === 0,
                  "asynchronous reset clears all outputs");
            @(negedge clk); rst_n = 1;
        end
    endtask

    initial begin
        // Several complete periods for each configuration; keep EN asserted
        // after a one-shot to expose an extra-count/extra-overflow bug.
        for (n = 0; n < 40; n = n + 1) begin
            reset_timer;
            p = $random(seed) & 7;
            l = $random(seed) & 31;
            c = ($random(seed) & 63) % (l + 3);
            s = n % 2;
            // Force boundary cases in addition to the random configurations.
            if (n == 0 || n == 1) begin p = 0; l = 0; c = 0; end
            if (n == 2 || n == 3) begin p = 0; l = 5; c = 0; end
            if (n == 4 || n == 5) begin p = 7; l = 9; c = 10; end
            @(negedge clk);
            psc = p; load = l; cmp = c; oneshot = s; en = 1;
            for (k = 1; k <= 3 * (p + 1) * (l + 1) + 3; k = k + 1) begin
                @(posedge clk); #1;
                ticks = k / (p + 1);
                wraps = ticks / (l + 1);
                expected_count = ticks % (l + 1);
                expected_ovf = (k % ((p + 1) * (l + 1)) == 0);
                expected_match = (k % (p + 1) == 0) && (expected_count == c);
                if (s && k >= (p + 1) * (l + 1)) begin
                    expected_count = 0;
                    expected_ovf = (k == (p + 1) * (l + 1));
                    expected_match = expected_ovf && (c == 0);
                    wraps = 1;
                end
                check(count === expected_count, "elapsed-clock count");
                check(ovf === expected_ovf, "overflow pulse timing");
                check(match === expected_match, "compare pulse timing");
                check(stop === (expected_ovf && (s != 0)), "one-shot stop pulse timing");
                check(tout === ((wraps % 2) != 0), "toggle parity");
            end
        end
        $display("40 configurations: periodic/one-shot, zero LOAD/CMP, unreachable CMP: checked");

        // A low EN rearms a completed one-shot; holding EN high did not.
        reset_timer;
        @(negedge clk); psc = 0; load = 2; cmp = 1; oneshot = 1; en = 1;
        repeat (7) @(negedge clk);
        check(count === 0 && tout === 1, "first shot stays stopped");
        en = 0;
        @(negedge clk); en = 1;
        repeat (3) @(negedge clk);
        check(count === 0 && stop === 1 && tout === 0, "EN low rearms second shot");

        reset_timer;
        @(negedge clk); psc = 2; load = 20; cmp = 19; oneshot = 0; en = 1;
        repeat (7) @(negedge clk);
        en = 0; held_count = count; held_tout = tout;
        repeat (9) begin
            @(posedge clk); #1;
            check(count === held_count && tout === held_tout && ovf === 0 && match === 0 && stop === 0,
                  "disabled timer holds state without events");
        end
        @(negedge clk); en = 1; clear = 1;
        @(posedge clk); #1;
        check(count === 0 && ovf === 0 && match === 0, "CLEAR takes priority over counting");
        @(negedge clk); clear = 0;
        repeat (2) begin @(posedge clk); #1; check(count === 0, "CLEAR restarts prescaler"); end
        @(posedge clk); #1;
        check(count === 1, "first tick after full prescaler interval");

        reset_timer;
        @(negedge clk); psc = 16'hffff; load = 32'hffffffff; cmp = 32'hffffffff; en = 1;
        repeat (65535) @(negedge clk);
        check(count === 0 && ovf === 0 && match === 0, "maximum PSC before first tick");
        @(negedge clk);
        check(count === 1 && ovf === 0 && match === 0, "maximum PSC first tick");
        $display("One-shot rearm, disable, clear and maximum prescaler: checked");

        // Assert reset between clock edges while the timer is active.
        #3 rst_n = 0; #1;
        check(count === 0 && tout === 0 && ovf === 0 && match === 0 && stop === 0,
              "reset during operation");
        if (errors == 0) $display("*** STEP 1 EXTRA PASS *** checks=%0d", checks);
        else $display("*** STEP 1 EXTRA FAIL *** errors=%0d checks=%0d", errors, checks);
        $finish;
    end
    initial begin #3000000; $display("*** STEP 1 EXTRA FAIL *** timeout"); $finish; end
endmodule
