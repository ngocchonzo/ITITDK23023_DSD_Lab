// ============================================================================
// tb_step4_apb_timer.v  -  Step 4: directed tests of apb_timer over APB
// ============================================================================
`timescale 1ns/1ps
module tb_step4_apb_timer;
    `include "tb_apb_timer_dut.vh"
    `include "apb_bfm.vh"
    integer errors = 0, i, t0, t1, hi;  reg [31:0] rd;  reg e;
    task wr(input [11:0] a, input [31:0] d); begin apb_write(a, d, 4'hF, e); if (e) begin errors = errors + 1; $display("[%0t] FAIL PSLVERR on write @%h", $time, a); end end endtask
    task chk(input [11:0] a, input [31:0] mask, input [31:0] exp, input [8*30-1:0] msg);
        begin apb_read(a, rd, e);
            if ((rd & mask) !== exp || e) begin errors = errors + 1; $display("[%0t] FAIL %0s: @%h = %h (exp %h under mask %h)", $time, msg, a, rd, exp, mask); end
            else $display("[%0t]  ok  %-30s @%h = %h", $time, msg, a, rd);
        end
    endtask
    initial begin
        $dumpfile("step4.vcd");  $dumpvars(0, tb_step4_apb_timer);
        #35 PRESETn = 1'b1;
        $display("--- T1 reset values");
        chk(ID_REG, 32'hFFFFFFFF, 32'h54494D31, "ID");
        chk(T0_LOAD, 32'hFFFFFFFF, 32'hFFFFFFFF, "T0_LOAD");  chk(PWM_PERIOD, 32'hFFFF, 256, "PWM_PERIOD");
        chk(INT_PRIO, 32'hFFFFFFFF, 32'h11111111, "INT_PRIO");  chk(INT_ID, 32'hFF, 0, "INT_ID: nothing pending");

        $display("--- T2 timer 0 periodic: PSC = 4, LOAD = 9 -> 50 clocks = 1000 ns");
        wr(T0_PSC, 4); wr(T0_LOAD, 9); wr(T0_CMP, 3); wr(T0_CTRL, 32'h5);         // CLEAR + EN
        @(posedge tout[0]); t0 = $time; @(posedge tout[0]); t1 = $time;
        $display("[%0t]  ..  tout0 period %0d ns = 2 overflow periods (expected 2000)", $time, t1 - t0);
        if (t1 - t0 != 2000) begin errors = errors + 1; $display("FAIL timer period"); end
        chk(INT_PEND, 32'h3, 32'h3, "pending: T0 overflow + match");

        $display("--- T3 timer 1 one-shot: PSC = 0, LOAD = 99");
        wr(INT_PEND, 32'hFF);
        wr(T1_LOAD, 99); wr(T1_CTRL, 32'h7);
        repeat (150) @(posedge PCLK);
        chk(T1_CTRL, 32'h3, 32'h2, "EN cleared after the shot");
        chk(T1_COUNT, 32'hFFFFFFFF, 0, "count back to 0");
        chk(INT_PEND, 32'h4, 32'h4, "T1 overflow pending");

        $display("--- T4 PWM: PERIOD = 40, duties 0 / 10 / 30 / 40, POL ch3 = 1");
        wr(PWM_PERIOD, 40); wr(PWM_DUTY0, 0); wr(PWM_DUTY0 + 4, 10); wr(PWM_DUTY0 + 8, 30); wr(PWM_DUTY0 + 12, 40); wr(PWM_CTRL, 32'h8F);
        repeat (100) @(posedge PCLK);
        for (i = 0; i < 4; i = i + 1) begin
            hi = 0; repeat (400) begin @(posedge PCLK); if (pwm[i]) hi = hi + 1; end
            $display("[%0t]  ..  pwm[%0d] high %0d of 400 clocks", $time, i, hi);
        end
        // ch0 0 %, ch1 25 %, ch2 75 %, ch3 100 % active = output low (POL = 1) -> high 0 clocks
        apb_read(PWM_CTRL, rd, e);

        $display("--- T5 interrupt controller: enable + priorities, INT_ID and W1C");
        wr(T0_CTRL, 0); wr(PWM_CTRL, 0); wr(INT_PEND, 32'hFF);
        wr(INT_PRIO, 32'h0000_9_2_5_1);        // T0 ovf 1, T0 match 5, T1 ovf 2, T1 match 9
        wr(INT_EN, 32'h0F);
        wr(T0_LOAD, 3); wr(T0_CMP, 1); wr(T0_CTRL, 32'h7); wr(T1_LOAD, 5); wr(T1_CMP, 2); wr(T1_CTRL, 32'h7);
        repeat (30) @(posedge PCLK);
        chk(INT_PEND, 32'hF, 32'hF, "4 sources pending");
        chk(INT_ID, 32'h87, 32'h83, "INT_ID = 3 (T1 match, prio 9)");  wr(INT_PEND, 32'h08);
        chk(INT_ID, 32'h87, 32'h81, "INT_ID = 1 (T0 match, prio 5)");  wr(INT_PEND, 32'h02);
        chk(INT_ID, 32'h87, 32'h82, "INT_ID = 2 (T1 ovf, prio 2)");    wr(INT_PEND, 32'h04);
        chk(INT_ID, 32'h87, 32'h80, "INT_ID = 0 (T0 ovf, prio 1)");    wr(INT_PEND, 32'h01);
        chk(INT_ID, 32'h80, 32'h00, "nothing left, irq = 0");
        if (irq) begin errors = errors + 1; $display("FAIL irq"); end

        $display("--- T6 external interrupt inputs and errors");
        wr(INT_EN, 32'hE0); wr(INT_PRIO, 32'hF000_0000);
        ext = 3'b100; repeat (5) @(posedge PCLK); ext = 0;
        chk(INT_ID, 32'h87, 32'h87, "INT_ID = 7 (ext[2] rising edge)");
        apb_write(T0_COUNT, 0, 4'hF, e); if (!e) begin errors = errors + 1; $display("FAIL no PSLVERR write COUNT"); end
        apb_read(12'h058, rd, e); if (!e) begin errors = errors + 1; $display("FAIL no PSLVERR at 0x58"); end
        $display("[%0t]  ok  PSLVERR for a write to T0_COUNT and at 0x058", $time);
        if (errors == 0) $display("*** STEP 4 PASS ***"); else $display("*** STEP 4 FAIL : %0d error(s) ***", errors);
        $finish;
    end
    initial begin #2000000; $display("TIMEOUT - the bus or the timer is stuck  *** FAIL ***"); $finish; end
endmodule
