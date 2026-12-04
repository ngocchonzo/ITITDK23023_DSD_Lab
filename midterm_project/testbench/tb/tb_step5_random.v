// ============================================================================
// tb_step5_random.v  -  Step 5: random configurations measured on the pins
//   per phase: random writes with random strobes to every RW register, checked
//   against a register model; then a random "sane" configuration is measured:
//   tout periods of both timers and the duty cycle of all 4 PWM channels;
//   meanwhile an "interrupt handler" thread services INT_ID and checks that it
//   names the highest-priority pending source (scoreboard on every INT_ID read).
// ============================================================================
`timescale 1ns/1ps
`ifndef SEED
 `define SEED 1
`endif
`ifndef NPHASE
 `define NPHASE 30
`endif
module tb_step5_random;
    `include "tb_apb_timer_dut.vh"
    `include "apb_bfm.vh"
`ifdef SVA
    apb_sva u_apb (.PCLK(PCLK), .PRESETn(PRESETn), .PSEL(PSEL), .PENABLE(PENABLE), .PWRITE(PWRITE), .PREADY(PREADY),
        .PSLVERR(PSLVERR), .PADDR(PADDR), .PWDATA(PWDATA), .PRDATA(PRDATA), .PSTRB(PSTRB));
    timer_sva u_tim (.clk(PCLK), .rst_n(PRESETn), .ovf({dut.u_t1.ovf, dut.u_t0.ovf}), .tout(tout), .stop({dut.u_t1.stop, dut.u_t0.stop}),
        .tm_match({dut.u_t1.match, dut.u_t0.match}),
        .t_en({dut.t_ctrl[1][0], dut.t_ctrl[0][0]}), .pwm(pwm), .pwm_en(dut.pwm_ctrl[3:0]), .pwm_pol(dut.pwm_ctrl[7:4]),
        .irq(irq), .ivalid(dut.ivalid), .pending(dut.pending), .ien(dut.ien), .iid(dut.iid), .iprio(dut.iprio));
`endif
    integer seed, errors = 0, ph, i, k, n_isr = 0, bl;
    reg [31:0] rd, v, m [0:21];  reg e;  reg [3:0] s;
    integer cv_src [0:7], cv_ph_psc [0:3], cv_ph_os = 0, cv_ph_psc_sum, cv_strb = 0, holes;
    // register model: mask of implemented bits for every index (0 = not RW)
    function [31:0] rwmask(input integer ix);
        case (ix) 0, 5: rwmask = 32'h3; 1, 6, 11, 12, 13, 14, 15, 16: rwmask = 32'hFFFF; 2, 3, 7, 8, 19: rwmask = 32'hFFFFFFFF;
                  10, 17: rwmask = 32'hFF; default: rwmask = 0; endcase
    endfunction
    // ---------- scoreboard on every INT_ID read (white-box pending, model enable/prio)
    always @(posedge PCLK) if (PRESETn && PSEL && PENABLE && !PWRITE && PADDR == INT_ID) begin : idchk
        reg [3:0] best; reg [2:0] eid; reg ev; integer j;
        best = 0; ev = 0; eid = 0;
        for (j = 0; j < 8; j = j + 1) if (dut.pending[j] && m[17][j] && m[19][4*j +: 4] > best) begin best = m[19][4*j +: 4]; eid = j; ev = 1; end
        if (PRDATA[7] !== ev || (ev && PRDATA[2:0] !== eid)) begin errors = errors + 1; $display("[%0t] SB FAIL INT_ID = %h expected valid %b id %0d", $time, PRDATA, ev, eid); end
    end
    // ---------- measurement helpers (black box: only the pins)
    task meas_tout(input integer t, input integer exp_ns);
        integer a, b; begin
            if (t == 0) begin @(posedge tout[0]); a = $time; @(posedge tout[0]); b = $time; end
            else        begin @(posedge tout[1]); a = $time; @(posedge tout[1]); b = $time; end
            if (b - a != 2 * exp_ns) begin errors = errors + 1; $display("[%0t] SB FAIL timer %0d: tout period %0d ns, expected %0d", $time, t, b - a, 2 * exp_ns); end
        end
    endtask
    task meas_pwm(input integer per_clk);
        integer c, n, hi [0:3], exp; begin
            for (c = 0; c < 4; c = c + 1) hi[c] = 0;
            @(posedge dut.u_pwm.pstart); @(posedge PCLK);
            for (n = 0; n < 3 * per_clk; n = n + 1) begin @(posedge PCLK); for (c = 0; c < 4; c = c + 1) if (pwm[c] ^ m[10][4 + c]) hi[c] = hi[c] + 1; end
            for (c = 0; c < 4; c = c + 1) begin
                exp = !m[10][c] ? 0 : 3 * (m[11][15:0] + 1) * ((m[13 + c][15:0] >= m[12][15:0]) ? m[12][15:0] : m[13 + c][15:0]);
                if (hi[c] != exp) begin errors = errors + 1; $display("[%0t] SB FAIL pwm %0d: active %0d clocks, expected %0d", $time, c, hi[c], exp); end
            end
        end
    endtask
    reg run_isr = 0;
    task isr;                                                   // poll INT_ID, clear the named source
        reg [31:0] id; reg ee; begin
            apb_read(INT_ID, id, ee);
            if (id[7]) begin cv_src[id[2:0]] = cv_src[id[2:0]] + 1; apb_write(INT_PEND, 32'h1 << id[2:0], 4'hF, ee); n_isr = n_isr + 1; end
        end
    endtask
    initial begin
        seed = `SEED; bfm_max_idle = 1;
        for (k = 0; k < 8; k = k + 1) cv_src[k] = 0;
        for (k = 0; k < 4; k = k + 1) cv_ph_psc[k] = 0;
        for (k = 0; k < 22; k = k + 1) m[k] = 0;
        m[2] = 32'hFFFFFFFF; m[7] = 32'hFFFFFFFF; m[12] = 256; m[19] = 32'h11111111;
        $dumpfile("step5.vcd");  $dumpvars(0, tb_step5_random);
        #100000 $dumpoff;
    end
    always begin                                                // external interrupt inputs toggle at random
        #(1000 + {$random(seed)} % 20000); ext = $random(seed);
    end
    initial begin
        #35 PRESETn = 1'b1;
        $display("=== apb_timer random test, SEED = %0d, %0d phases ===", `SEED, `NPHASE);
        for (ph = 0; ph < `NPHASE; ph = ph + 1) begin
            // (a) random register writes with random strobes, read back every RW register
            for (i = 0; i < 25; i = i + 1) begin
                k = {$random(seed)} % 22; if (k == 0 || k == 5) k = k + 1;     // CTRL written below
                s = ({$random(seed)} % 3 == 0) ? $random(seed) : 4'hF; if (s != 4'hF) cv_strb = cv_strb + 1;
                v = $random(seed);
                apb_write(k * 4, v, s, e);
                if (rwmask(k)) for (bl = 0; bl < 4; bl = bl + 1) if (s[bl]) m[k][8*bl +: 8] = v[8*bl +: 8] & (rwmask(k) >> (8*bl));
                if (k == 18 && s[0]) ; // W1C, not modelled here
            end
            for (k = 0; k < 22; k = k + 1) if (rwmask(k)) begin
                apb_read(k * 4, rd, e);
                if (rd !== (m[k] & rwmask(k))) begin errors = errors + 1; $display("[%0t] SB FAIL reg %0d = %h model %h", $time, k, rd, m[k] & rwmask(k)); end
            end
            // (b) a measurable configuration
            m[1] = {$random(seed)} % 4;  m[2] = 2 + {$random(seed)} % 30;  m[3] = {$random(seed)} % 20;
            m[6] = {$random(seed)} % 4;  m[7] = 2 + {$random(seed)} % 30;  m[8] = {$random(seed)} % 20;
            m[11] = {$random(seed)} % 3; m[12] = 4 + {$random(seed)} % 40;
            for (k = 13; k < 17; k = k + 1) m[k] = {$random(seed)} % 50;
            m[10] = $random(seed) & 8'hFF; m[17] = $random(seed) & 8'hFF; m[19] = $random(seed);
            if (m[10][3:0] == 0) m[10][0] = 1'b1;                     // the period counter needs one enabled channel
            for (k = 1; k < 20; k = k + 1) if (rwmask(k) && k != 5) apb_write(k * 4, m[k], 4'hF, e);
            apb_write(T0_CTRL, 32'h5, 4'hF, e); apb_write(T1_CTRL, 32'h5, 4'hF, e); m[0] = 1; m[5] = 1;
            run_isr = 1;
            fork
                begin meas_tout(0, 20 * (m[1] + 1) * (m[2] + 1)); meas_tout(1, 20 * (m[6] + 1) * (m[7] + 1)); meas_pwm((m[11] + 1) * m[12]); run_isr = 0; end
                begin while (run_isr) isr; end
            join
            // (c) one-shot of timer 0 in some phases
            if (ph % 3 == 0) begin
                apb_write(T0_CTRL, 32'h7, 4'hF, e);
                cv_ph_os = cv_ph_os + 1;
                cv_ph_psc[m[1]] = cv_ph_psc[m[1]] + 1;
                repeat ((m[1] + 1) * (m[2] + 1) + 10) @(posedge PCLK);
                apb_read(T0_CTRL, rd, e);
                if (rd[0]) begin errors = errors + 1; $display("[%0t] SB FAIL one-shot still enabled", $time); end
                apb_read(T0_COUNT, rd, e);
                if (rd !== 0) begin errors = errors + 1; $display("[%0t] SB FAIL one-shot count %0d", $time, rd); end
                m[0] = 2;
            end
            apb_write(T0_CTRL, 0, 4'hF, e); apb_write(T1_CTRL, 0, 4'hF, e); m[0] = 0; m[5] = 0;
        end
        $write("--- coverage: interrupts serviced per source:"); for (k = 0; k < 8; k = k + 1) $write(" %0d", cv_src[k]); $write("\n");
        $display("--- one-shot phases by Timer 0 PSC:");
        cv_ph_psc_sum = 0;
        for (k = 0; k < 4; k = k + 1) begin
            $display("    PSC %0d -> %0d phase(s)", k, cv_ph_psc[k]);
            cv_ph_psc_sum = cv_ph_psc_sum + cv_ph_psc[k];
        end
        $display("    TOTAL -> %0d phase(s)", cv_ph_psc_sum);
        if (cv_ph_psc_sum != cv_ph_os) begin
            errors = errors + 1;
            $display("COVERAGE FAIL: PSC-bin total %0d differs from one-shot phase total %0d", cv_ph_psc_sum, cv_ph_os);
        end
        $display("    phases %0d, one-shot phases %0d, partial-strobe writes %0d, interrupts serviced %0d", `NPHASE, cv_ph_os, cv_strb, n_isr);
        holes = !cv_ph_os + !cv_strb;
        for (k = 0; k < 4; k = k + 1) if (!cv_ph_psc[k]) holes = holes + 1;
        for (k = 0; k < 8; k = k + 1) if (!cv_src[k]) holes = holes + 1;
        $display("    coverage holes: %0d", holes);
        $display("--- %0d mismatches", errors);
        if (errors == 0 && holes == 0) $display("*** STEP 5 PASS ***"); else $display("*** STEP 5 FAIL ***");
        $finish;
    end
    initial begin #100000000; $display("TIMEOUT - the bus or the timer is stuck  *** FAIL ***"); $finish; end
endmodule
