`timescale 1ns/1ps
// Black-box output checks derived from elapsed clocks after a period start.
module tb_step2_pwm_extra;
    reg clk = 0;
    always #10 clk = ~clk;
    reg rst_n = 0;
    reg [3:0] en = 0, pol = 0;
    reg [15:0] psc = 0, period = 0;
    reg [63:0] duty = 0;
    wire [3:0] out;
    wire pstart;
    wire [15:0] cnt;
    integer errors = 0, checks = 0, seed = 2603;
    integer n, c, p, s, k;
    reg [63:0] d;
    reg [3:0] enables, polarities;

    pwm4 dut (.clk(clk), .rst_n(rst_n), .en(en), .pol(pol),
        .psc(psc), .period(period), .duty(duty), .out(out), .pstart(pstart), .cnt(cnt));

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

    task configure;
        input integer p, s;
        input [63:0] d;
        input [3:0] enables, polarities;
        begin
            @(negedge clk); rst_n = 0; en = 0;
            #1;
            check(out === 0 && cnt === 0 && pstart === 0, "reset output state");
            @(negedge clk);
            period = p; psc = s; duty = d; pol = polarities;
            en = enables; rst_n = 1;
        end
    endtask

    task check_static;
        input integer p, s;
        input [63:0] d;
        input [3:0] enables, polarities;
        integer k, c, length, phase, expected;
        begin
            configure(p, s, d, enables, polarities);
            // PERIOD=0 is handled as one tick, as specified by the supplied last signal.
            length = ((p == 0) ? 1 : p) * (s + 1);
            @(posedge pstart);
            for (k = 0; k < 3 * length; k = k + 1) begin
                @(posedge clk); #1;
                phase = (k % length) / (s + 1);
                for (c = 0; c < 4; c = c + 1) begin
                    expected = enables[c] && (phase < d[16*c +: 16]);
                    check((out[c] ^ polarities[c]) === (expected != 0), "active output matches elapsed phase");
                end
                check(pstart === (((k + 1) % length) == 0), "period-start pulse timing");
            end
        end
    endtask

    task check_update;
        input integer old_duty, new_duty, prescale;
        integer k, length, expected;
        begin
            configure(20, prescale, {48'd0, 16'd0} | old_duty, 4'hf, 4'h0);
            length = 20 * (prescale + 1);
            @(posedge pstart);
            for (k = 0; k < length; k = k + 1) begin
                @(posedge clk); #1;
                expected = ((k / (prescale + 1)) < old_duty);
                check(out[0] === (expected != 0), "current period retains old duty after write");
                if (k == 5 * (prescale + 1)) begin
                    @(negedge clk); duty[15:0] = new_duty;
                end
            end
            // The previous sample was the wrap edge. Registered output uses
            // the freshly captured shadow duty beginning with the next clock.
            for (k = 0; k < length; k = k + 1) begin
                @(posedge clk); #1;
                expected = ((k / (prescale + 1)) < new_duty);
                check(out[0] === (expected != 0), "next period uses the complete new duty");
            end
        end
    endtask

    initial begin
        check_static(1, 0, {16'd65535, 16'd2, 16'd1, 16'd0}, 4'hf, 4'ha);
        check_static(0, 3, {16'd0, 16'd1, 16'd65535, 16'd0}, 4'hf, 4'h5);
        check_static(65535, 0, {16'd65535, 16'd32768, 16'd1, 16'd0}, 4'hf, 4'h0);
        for (n = 0; n < 24; n = n + 1) begin
            p = 2 + (($random(seed) & 63) % 31);
            s = $random(seed) & 7;
            enables = ($random(seed) & 15) | 1;
            polarities = $random(seed) & 15;
            for (c = 0; c < 4; c = c + 1)
                d[16*c +: 16] = ($random(seed) & 127) % (p + 3);
            check_static(p, s, d, enables, polarities);
        end
        $display("27 static configurations: polarity, masks, saturation, PERIOD 0/1/65535: checked");
        check_update(2, 15, 0);
        check_update(15, 2, 0);
        check_update(0, 20, 3);
        check_update(20, 0, 3);
        $display("Four mid-period duty changes: increasing/decreasing and 0/100 percent: checked");

        @(negedge clk); en = 0; pol = 4'ha;
        repeat (12) begin
            @(posedge clk); #1;
            check(out === 4'ha && cnt === 0 && pstart === 0, "all disabled gives inactive levels and stopped counter");
        end
        @(negedge clk); en = 4'hf;
        @(posedge pstart);
        @(negedge clk); #3 rst_n = 0; #1;
        check(out === 0 && cnt === 0 && pstart === 0, "reset during running PWM");
        if (errors == 0) $display("*** STEP 2 EXTRA PASS *** checks=%0d", checks);
        else $display("*** STEP 2 EXTRA FAIL *** errors=%0d checks=%0d", errors, checks);
        $finish;
    end
    initial begin #10000000; $display("*** STEP 2 EXTRA FAIL *** timeout"); $finish; end
endmodule
