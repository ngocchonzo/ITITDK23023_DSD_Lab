// ============================================================================
// de2_115_top.v  -  T5 APB timer / PWM / interrupt controller demo on DE2-115
//   LEDR0-3 / LEDG0-3 : PWM 0-3 (LEDG = same signals)   LEDG8 : timer-1 blink   LEDG7 : interrupt
//   SW[7:0] duty of PWM 1, SW17 clears interrupt source 5; KEY[3:1] -> sources 7..5
//   HEX2-0 duty of PWM 0                                GPIO[0] : PWM 3, 1 kHz tone for a buzzer
// ============================================================================
module de2_115_top (
    input  wire        CLOCK_50,
    input  wire [3:0]  KEY,
    input  wire [17:0] SW,
    output wire [17:0] LEDR,
    output wire [8:0]  LEDG,
    output wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7,
    inout  wire [35:0] GPIO
);
    wire clk = CLOCK_50, rst_n;
    rst_sync u_rst (.clk(clk), .rst_n_in(KEY[0]), .rst_n_out(rst_n));
    wire [3:0] pwm;  wire [1:0] tout;  wire irq, bus_err;  wire [9:0] duty0;
    timer_system u_sys (.clk(clk), .rst_n(rst_n), .sw(SW[7:0]), .sw_clear(SW[17]), .ext(~KEY[3:1]),
        .pwm(pwm), .tout(tout), .irq(irq), .duty0(duty0), .bus_err(bus_err));
    assign LEDR = {13'd0, bus_err, pwm};
    assign LEDG = {tout[1], irq, 3'd0, pwm};
    assign GPIO[0] = pwm[3];  assign GPIO[35:1] = 35'bz;
    hex7seg h0 (.hex(duty0[3:0]), .blank(1'b0), .seg(HEX0));
    hex7seg h1 (.hex(duty0[7:4]), .blank(1'b0), .seg(HEX1));
    hex7seg h2 (.hex({2'b00, duty0[9:8]}), .blank(1'b0), .seg(HEX2));
    assign HEX3 = 7'h7F; assign HEX4 = 7'h7F; assign HEX5 = 7'h7F; assign HEX6 = 7'h7F; assign HEX7 = 7'h7F;
    wire unused = &{1'b0, SW[16:8]};
endmodule
