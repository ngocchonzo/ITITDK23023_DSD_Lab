// ============================================================================
// tb_step2_pwm.v  -  Step 2: 4-channel PWM - duty measured on every channel
// ============================================================================
`timescale 1ns/1ps
module tb_step2_pwm;
    reg clk = 1'b0;  always #10 clk = ~clk;
    reg rst_n = 1'b0;  reg [3:0] en = 0, pol = 0;  reg [15:0] psc = 0, period = 10;  reg [63:0] duty = 0;
    wire [3:0] out;  wire pstart;  wire [15:0] cnt;
    pwm4 dut (.clk(clk), .rst_n(rst_n), .en(en), .pol(pol), .psc(psc), .period(period), .duty(duty), .out(out), .pstart(pstart), .cnt(cnt));
        wire [15:0] shadow0_for_wave;
    assign shadow0_for_wave = dut.sh[0];
    integer errors = 0, hi [0:3], tot, ch, i, glitch = 0;
    reg [3:0] prev;
    task measure(input integer nper);          // count active clocks per channel over nper periods
        integer c; begin
            @(posedge pstart); @(posedge clk);
            for (c = 0; c < 4; c = c + 1) hi[c] = 0; tot = 0;
            repeat (nper * (psc + 1) * period) begin
                @(posedge clk); tot = tot + 1;
                for (c = 0; c < 4; c = c + 1) if (out[c] ^ pol[c]) hi[c] = hi[c] + 1;
            end
        end
    endtask
    task check(input [15:0] p, input [15:0] s, input [63:0] d, input [3:0] pl);
        integer c, exp; begin
            @(negedge clk); period = p; psc = s; duty = d; pol = pl; en = 4'hF;
            repeat (3) @(posedge pstart);
            measure(4);
            for (c = 0; c < 4; c = c + 1) begin
                exp = 4 * (s + 1) * ((d[16*c +: 16] >= p) ? p : d[16*c +: 16]);
                if (hi[c] != exp) begin errors = errors + 1; $display("FAIL ch%0d period %0d duty %0d: %0d active clocks, expected %0d", c, p, d[16*c +: 16], hi[c], exp); end
            end
            $display("PERIOD=%0d PSC=%0d POL=%b: duties %0d %0d %0d %0d -> %0d%% %0d%% %0d%% %0d%%", p, s, pl,
                     d[15:0], d[31:16], d[47:32], d[63:48], 100*hi[0]/tot, 100*hi[1]/tot, 100*hi[2]/tot, 100*hi[3]/tot);
        end
    endtask
    initial begin
        $dumpfile("step2.vcd");  $dumpvars(0, tb_step2_pwm);
        #35 rst_n = 1'b1;
        check(10, 0, {16'd10, 16'd7, 16'd3, 16'd0}, 4'b0000);
        check(100, 1, {16'd250, 16'd99, 16'd50, 16'd1}, 4'b0000);
        check(16, 3, {16'd12, 16'd8, 16'd4, 16'd2}, 4'b1010);
        // duty change in the middle of a period: the output must not glitch (one pulse per period)
        @(negedge clk); period = 20; psc = 0; pol = 0; duty = {48'd0, 16'd2};
        repeat (2) @(posedge pstart); repeat (5) @(negedge clk); duty[15:0] = 16'd15;    // count is 5: already low
        prev = out; i = 0;
        repeat (40) begin @(posedge clk); if (out[0] && !prev[0]) i = i + 1; prev = out; end
        $display("duty 2 -> 15 written at count 5: %0d rising edges in the next 2 periods (expected 2: no extra pulse)", i);
        if (i != 2) begin errors = errors + 1; $display("FAIL glitch"); end
        @(negedge clk); en = 4'b0101; pol = 4'b0011; repeat (30) @(negedge clk);
        if (out[1] !== 1'b1 || out[3] !== 1'b0) begin errors = errors + 1; $display("FAIL disabled channels not at their inactive level"); end
        else $display("disabled channels 1 and 3 show their inactive level (POL 1 -> 1, POL 0 -> 0)");
        if (errors == 0) $display("*** STEP 2 PASS ***"); else $display("*** STEP 2 FAIL : %0d error(s) ***", errors);
        $finish;
    end
    initial begin #400000; $display("TIMEOUT - the design never reached the end of the test  *** FAIL ***"); $finish; end
endmodule
