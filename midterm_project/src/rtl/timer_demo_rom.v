// ============================================================================
// timer_demo_rom.v  -  The demo "driver program" for apb_prog_seq (T5)
//   PWM: 1 us tick, period 1000 -> 1 kHz; channel 0 ramps up every 10 ms (timer 0
//   interrupt), channel 1 = switches, channel 2 = 50 %, channel 3 = 50 % (buzzer tone)
//   Timer 1: 250 ms period, tout1 blinks an LED. External input 0 (a button)
//   raises interrupt source 5 with the highest priority; SW9 clears it.
//   slot1 = current duty of channel 0
// ============================================================================
module timer_demo_rom #(
    parameter [31:0] TICK_PSC = 32'd49999,   // timer prescaler: 1 ms tick at 50 MHz
    parameter [31:0] PWM_PSC  = 32'd49       // PWM prescaler:   1 us tick
) (
    input  wire [7:0]  pc,
    output reg  [91:0] instr
);
    function [91:0] I; input [3:0] op; input [3:0] sl; input [11:0] a; input [31:0] d; input [31:0] m;
        I = {op, sl, a, d, m, 8'h00}; endfunction
    localparam WR = 4'd1, WRIN = 4'd2, WRSLOT = 4'd3, POLL = 4'd5, JMP = 4'd7, ADDI = 4'd9, ANDI = 4'd10;
    localparam T0_CTRL = 12'h00, T0_PSC = 12'h04, T0_LOAD = 12'h08, T1_CTRL = 12'h14, T1_PSC = 12'h18, T1_LOAD = 12'h1C,
               PWM_CTRL = 12'h28, PWM_PSC_R = 12'h2C, PWM_PER = 12'h30, DUTY0 = 12'h34, DUTY1 = 12'h38, DUTY2 = 12'h3C, DUTY3 = 12'h40,
               INT_EN = 12'h44, INT_PEND = 12'h48, INT_PRIO = 12'h4C;
    always @(*) begin
        case (pc)
            8'd0 : instr = I(WR,   0, PWM_PSC_R, PWM_PSC, 0);
            8'd1 : instr = I(WR,   0, PWM_PER,   32'd1000, 0);
            8'd2 : instr = I(WR,   0, DUTY2,     32'd500, 0);
            8'd3 : instr = I(WR,   0, DUTY3,     32'd500, 0);
            8'd4 : instr = I(WR,   0, PWM_CTRL,  32'h0F, 0);
            8'd5 : instr = I(WR,   0, T0_PSC,    TICK_PSC, 0);
            8'd6 : instr = I(WR,   0, T0_LOAD,   32'd9, 0);            // 10 ticks = 10 ms
            8'd7 : instr = I(WR,   0, T1_PSC,    TICK_PSC, 0);
            8'd8 : instr = I(WR,   0, T1_LOAD,   32'd249, 0);          // 250 ms
            8'd9 : instr = I(WR,   0, INT_PRIO,  32'h0090_0002, 0);    // source 0: 2, source 5: 9
            8'd10: instr = I(WR,   0, INT_EN,    32'h21, 0);
            8'd11: instr = I(WR,   0, T0_CTRL,   32'h5, 0);            // clear + enable
            8'd12: instr = I(WR,   0, T1_CTRL,   32'h5, 0);
            // -- loop: wait for the timer-0 interrupt, ramp duty 0, copy the switches to duty 1
            8'd13: instr = I(POLL, 0, INT_PEND,  32'h1, 32'h1);
            8'd14: instr = I(WR,   0, INT_PEND,  32'h1, 0);            // W1C
            8'd15: instr = I(ADDI, 1, 12'h0,     32'd8, 0);
            8'd16: instr = I(ANDI, 1, 12'h0,     32'd1023, 0);
            8'd17: instr = I(WRSLOT,1, DUTY0,    0, 0);
            8'd18: instr = I(WRIN, 0, DUTY1,     32'h0, 32'h0FF0);     // switches x 16
            8'd19: instr = I(WRIN, 0, INT_PEND,  32'h0, 32'h0020);     // ext_in[5] = SW9 clears source 5
            8'd20: instr = I(JMP,  0, 12'h0,     32'd13, 0);
            default: instr = 92'd0;
        endcase
    end
endmodule
