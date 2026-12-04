// ============================================================================
// timer_sva.sv  -  Assertions for apb_timer (bound to internal signals by the tb)
// ============================================================================
module timer_sva (
    input logic       clk, rst_n,
    input logic [1:0] ovf, tout, stop, t_en, tm_match,
    input logic [3:0] pwm, pwm_en, pwm_pol,
    input logic       irq, ivalid,
    input logic [7:0] pending, ien,
    input logic [2:0] iid,
    input logic [31:0] iprio
);
    default clocking cb @(posedge clk); endclocking
    default disable iff (!rst_n);
    for (genvar k = 0; k < 2; k++) begin : g_t
        // the toggle output changes exactly when an overflow is reported
        a_tout : assert property ($changed(tout[k]) |-> ovf[k]) else $error("timer %0d: tout changed without overflow", k);
        // one-shot: EN is cleared in the clock after the stop pulse
        a_shot : assert property (stop[k] |=> !t_en[k]) else $error("timer %0d: EN still set after a one-shot", k);
        // a disabled timer never overflows
        a_off  : assert property (!t_en[k] && !$past(t_en[k]) |-> !ovf[k]) else $error("timer %0d: overflow while disabled", k);
        // a disabled timer never reports a compare match
        a_match_off : assert property (!t_en[k] && !$past(t_en[k]) |-> !tm_match[k]) else $error("timer %0d: match while disabled", k);
    end
    for (genvar i = 0; i < 4; i++) begin : g_p
        // a disabled PWM channel shows its inactive level (one clock after disabling)
        a_pwm_off : assert property (!pwm_en[i] && !$past(pwm_en[i]) && $stable(pwm_pol[i]) |-> pwm[i] == pwm_pol[i]) else $error("pwm %0d not inactive", i);
    end
    // the interrupt output and INT_ID agree with pending, enable and priority
    a_irq   : assert property (irq == ivalid) else $error("irq differs from INT_ID.VALID");
    a_id    : assert property (ivalid |-> pending[iid] && ien[iid] && iprio[4*iid +: 4] != 0) else $error("INT_ID names a source that may not interrupt");
endmodule
