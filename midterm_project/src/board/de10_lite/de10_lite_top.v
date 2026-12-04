// ============================================================================
// de10_lite_top.v  -  T5 APB timer / PWM / interrupt controller demo on DE10-Lite
//   LEDR0 : PWM 0, brightness ramps every 10 ms (timer-0 interrupt)
//   LEDR1 : PWM 1, brightness set by SW[7:0]       LEDR2-3 : PWM 2-3 (50 %)
//   LEDR9 : timer-1 toggle output (2 Hz blink)       LEDR8 : interrupt line
//   KEY1  : external interrupt (source 5, highest priority) - SW9 clears it
//   HEX2-0: duty of PWM 0 (hex)                      ARDUINO_IO[3]: PWM 3 = 1 kHz tone for a buzzer
// ============================================================================
module de10_lite_top (
    input  wire        MAX10_CLK1_50,
    input  wire [1:0]  KEY,
    input  wire [9:0]  SW,
    output wire [9:0]  LEDR,
    output wire [7:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
    inout  wire [15:0] ARDUINO_IO
);
    wire clk = MAX10_CLK1_50, rst_n;
    rst_sync u_rst (.clk(clk), .rst_n_in(KEY[0]), .rst_n_out(rst_n));
    wire [3:0] pwm;  wire [1:0] tout;  wire irq, bus_err;  wire [9:0] duty0;
    timer_system u_sys (.clk(clk), .rst_n(rst_n), .sw(SW[7:0]), .sw_clear(SW[9]), .ext({2'b00, ~KEY[1]}),
        .pwm(pwm), .tout(tout), .irq(irq), .duty0(duty0), .bus_err(bus_err));
    assign LEDR = {tout[1], irq, 3'd0, bus_err, pwm};
    assign ARDUINO_IO[3] = pwm[3];
    assign ARDUINO_IO[2:0] = 3'bz;  assign ARDUINO_IO[15:4] = 12'bz;
    wire [6:0] s0, s1, s2;
    hex7seg h0 (.hex(duty0[3:0]), .blank(1'b0), .seg(s0));
    hex7seg h1 (.hex(duty0[7:4]), .blank(1'b0), .seg(s1));
    hex7seg h2 (.hex({2'b00, duty0[9:8]}), .blank(1'b0), .seg(s2));
    assign HEX0 = {1'b1, s0}; assign HEX1 = {1'b1, s1}; assign HEX2 = {1'b1, s2};
    assign HEX3 = 8'hFF; assign HEX4 = 8'hFF; assign HEX5 = 8'hFF;
    wire unused = &{1'b0, SW[8]};
endmodule
