// ============================================================================
// tb_step1_timer.v  -  Step 1: 32-bit timer - periods, one-shot, compare match
// ============================================================================
`timescale 1ns/1ps
module tb_step1_timer;
    reg clk = 1'b0;  always #10 clk = ~clk;
    reg rst_n = 1'b0, en = 0, oneshot = 0, clear = 0;  reg [15:0] psc = 0;  reg [31:0] load = 9, cmp = 3;
    wire [31:0] count;  wire ovf, match, stop, tout;
    timer32 dut (.clk(clk), .rst_n(rst_n), .en(en), .oneshot(oneshot), .clear(clear), .psc(psc), .load(load), .cmp(cmp),
        .count(count), .ovf(ovf), .match(match), .stop(stop), .tout(tout));
    integer errors = 0, n_ovf = 0, n_match = 0, t_prev = 0, per = 0, i, j;
    reg [15:0] P [0:3]; reg [31:0] LD [0:3];
    always @(posedge clk) if (rst_n) begin
        if (ovf) begin if (t_prev) per = $time - t_prev; t_prev = $time; n_ovf = n_ovf + 1; end
        if (match && en) begin n_match = n_match + 1; if (count !== cmp) begin errors = errors + 1; $display("[%0t] FAIL match pulse while count = %0d (cmp %0d)", $time, count, cmp); end end
    end
    initial begin
        P[0] = 0; LD[0] = 9;  P[1] = 4; LD[1] = 7;  P[2] = 1; LD[2] = 0;  P[3] = 9; LD[3] = 19;
        $dumpfile("step1.vcd");  $dumpvars(0, tb_step1_timer);
        #35 rst_n = 1'b1;
        for (i = 0; i < 4; i = i + 1) begin
            @(negedge clk); en = 0; clear = 1; psc = P[i]; load = LD[i]; cmp = LD[i] / 2; @(negedge clk); clear = 0;
            n_ovf = 0; n_match = 0; t_prev = 0; en = 1;
            repeat (5 * (P[i] + 1) * (LD[i] + 1) + 3) @(negedge clk);
            $display("periodic PSC=%0d LOAD=%0d: period %0d ns (expected %0d), %0d overflows, %0d matches",
                     P[i], LD[i], per, 20 * (P[i] + 1) * (LD[i] + 1), n_ovf, n_match);
            if (per != 20 * (P[i] + 1) * (LD[i] + 1) || n_ovf < 5 || n_ovf > 6 || n_match != n_ovf) begin errors = errors + 1; $display("FAIL"); end
        end
        // one-shot: exactly one overflow and one stop pulse, then the count stays 0 when en drops
        @(negedge clk); en = 0; clear = 1; psc = 0; load = 5; cmp = 2; oneshot = 1;   // PSC = 0: the hardest case
        @(negedge clk); clear = 0; n_ovf = 0; n_match = 0;
        fork
            begin en = 1; @(posedge stop); @(negedge clk); @(negedge clk); en = 0; end   // EN is cleared one clock after stop (as in apb_timer)
            begin repeat (200) @(negedge clk); end
        join
        $display("one-shot PSC=0 LOAD=5: %0d overflow, %0d match, count after stop = %0d", n_ovf, n_match, count);
        if (n_ovf != 1 || n_match != 1 || count !== 0) begin errors = errors + 1; $display("FAIL one-shot"); end
        // tout toggles at every overflow
        oneshot = 0; @(negedge clk); psc = 0; load = 3; en = 1; j = tout; n_ovf = 0;
        repeat (8 * 4) @(negedge clk);
        en = 0; repeat (3) @(negedge clk);                 // stop, let the last ovf pulse be counted
        $display("tout after %0d overflows = %b (started at %0d)", n_ovf, tout, j);
        if (tout !== (j[0] ^ n_ovf[0])) begin errors = errors + 1; $display("FAIL tout"); end
        if (errors == 0) $display("*** STEP 1 PASS ***"); else $display("*** STEP 1 FAIL : %0d error(s) ***", errors);
        $finish;
    end
    initial begin #200000; $display("TIMEOUT - the design never reached the end of the test  *** FAIL ***"); $finish; end
endmodule
