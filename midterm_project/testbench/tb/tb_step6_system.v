// ============================================================================
// tb_step6_system.v  -  Step 6: complete system (prescalers scaled down for simulation)
// ============================================================================
`timescale 1ns/1ps
module tb_step6_system;
    reg clk = 1'b0;  always #10 clk = ~clk;
    reg rst_n = 1'b0;  reg [7:0] sw = 8'd20;  reg sw_clear = 0;  reg [2:0] ext = 0;
    wire [3:0] pwm;  wire [1:0] tout;  wire irq, bus_err;  wire [9:0] duty0;
    // simulation: timer tick = 10 clocks, PWM tick = 1 clock (PWM period 1000 clocks)
    timer_system #(.TICK_PSC(32'd9), .PWM_PSC(32'd0)) dut (.clk(clk), .rst_n(rst_n), .sw(sw), .sw_clear(sw_clear), .ext(ext),
        .pwm(pwm), .tout(tout), .irq(irq), .duty0(duty0), .bus_err(bus_err));
    integer errors = 0, d0, d1, hi, n;
    task duty_of(input integer ch, output integer h);
        begin @(posedge dut.u_tim.u_pwm.pstart); @(posedge clk); h = 0; repeat (1000) begin @(posedge clk); if (pwm[ch]) h = h + 1; end end
    endtask
    initial begin
        $dumpfile("step6.vcd");  $dumpvars(0, tb_step6_system);
        #55 rst_n = 1'b1;
        wait (dut.pc == 8'd13); d0 = duty0;
        repeat (3) @(posedge dut.u_tim.u_t0.ovf); repeat (30) @(posedge clk);
        $display("[%0t] duty0 after 3 timer-0 interrupts: %0d (+8 each)", $time, duty0);
        if (duty0 != d0 + 24) errors = errors + 1;
        duty_of(1, hi); $display("[%0t] channel 1 (switches = 20 -> duty 320): %0d of 1000 clocks active", $time, hi); if (hi != 320) errors = errors + 1;
        duty_of(2, hi); $display("[%0t] channel 2: %0d of 1000 (50 %%)", $time, hi); if (hi != 500) errors = errors + 1;
        @(posedge tout[1]); d1 = $time; @(posedge tout[1]);
        $display("[%0t] tout1 period %0d ns (2 x 250 ticks x 10 clocks = 100000)", $time, $time - d1); if ($time - d1 != 100000) errors = errors + 1;
        ext = 3'b001; repeat (10) @(posedge clk); ext = 0; repeat (5) @(posedge clk);
        $display("[%0t] button -> source 5 pending: irq = %b, INT_ID = %0d", $time, irq, dut.u_tim.iid); if (!irq || dut.u_tim.iid != 5) errors = errors + 1;
        sw_clear = 1; wait (dut.pc == 8'd20); wait (dut.pc == 8'd13); repeat (5) @(posedge clk); sw_clear = 0;
        $display("[%0t] SW9 cleared source 5: pending = %b", $time, dut.u_tim.pending[5]); if (dut.u_tim.pending[5] || bus_err) errors = errors + 1;
        if (errors == 0) $display("*** STEP 6 PASS ***"); else $display("*** STEP 6 FAIL : %0d error(s) ***", errors);
        $finish;
    end
    initial begin #3000000; $display("TIMEOUT - the design never reached the end of the test  *** FAIL ***"); $finish; end
endmodule
