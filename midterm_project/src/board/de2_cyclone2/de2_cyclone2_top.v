// ============================================================================
// de2_cyclone2_top.v
// T5 APB Timer / PWM / Interrupt Controller demo
// Board: Terasic DE2 - Cyclone II EP2C35F672C6
//
// KEY[0]   : reset, active low
// KEY[3:1] : external interrupt sources 7..5
// SW[7:0]  : PWM channel 1 duty control
// SW[17]   : clear interrupt source 5
//
// LEDR[3:0] : PWM channels 0..3
// LEDR[4]   : APB bus error
// LEDG[3:0] : PWM channels 0..3
// LEDG[7]   : interrupt request
// LEDG[8]   : timer output
// HEX2..0   : PWM channel 0 duty value
// ============================================================================

module de2_cyclone2_top (
    input  wire        CLOCK_50,
    input  wire [3:0]  KEY,
    input  wire [17:0] SW,

    output wire [17:0] LEDR,
    output wire [8:0]  LEDG,

    output wire [6:0] HEX0,
    output wire [6:0] HEX1,
    output wire [6:0] HEX2,
    output wire [6:0] HEX3,
    output wire [6:0] HEX4,
    output wire [6:0] HEX5,
    output wire [6:0] HEX6,
    output wire [6:0] HEX7
);

    wire clk;
    wire rst_n;

    wire [3:0] pwm;
    wire [1:0] tout;
    wire       irq;
    wire       bus_err;
    wire [9:0] duty0;

    assign clk = CLOCK_50;

    // KEY[0] is active-low reset.
    rst_sync u_rst (
        .clk       (clk),
        .rst_n_in  (KEY[0]),
        .rst_n_out (rst_n)
    );

    timer_system u_system (
        .clk      (clk),
        .rst_n    (rst_n),

        .sw       (SW[7:0]),
        .sw_clear (SW[17]),

        // DE2 push buttons are active low.
        .ext      (~KEY[3:1]),

        .pwm      (pwm),
        .tout     (tout),
        .irq      (irq),
        .duty0    (duty0),
        .bus_err  (bus_err)
    );

    // Red LEDs: PWM and APB error status.
    assign LEDR[3:0]  = pwm;
    assign LEDR[4]    = bus_err;
    assign LEDR[17:5] = 13'd0;

    // Green LEDs: PWM, interrupt and timer status.
    assign LEDG[3:0] = pwm;
    assign LEDG[4]   = tout[0];
    assign LEDG[5]   = bus_err;
    assign LEDG[6]   = 1'b0;
    assign LEDG[7]   = irq;
    assign LEDG[8]   = tout[1];

    // Display PWM channel 0 duty value in hexadecimal.
    hex7seg u_hex0 (
        .hex   (duty0[3:0]),
        .blank (1'b0),
        .seg   (HEX0)
    );

    hex7seg u_hex1 (
        .hex   (duty0[7:4]),
        .blank (1'b0),
        .seg   (HEX1)
    );

    hex7seg u_hex2 (
        .hex   ({2'b00, duty0[9:8]}),
        .blank (1'b0),
        .seg   (HEX2)
    );

    // Blank unused displays. DE2 seven-segment outputs are active low.
    assign HEX3 = 7'h7F;
    assign HEX4 = 7'h7F;
    assign HEX5 = 7'h7F;
    assign HEX6 = 7'h7F;
    assign HEX7 = 7'h7F;

    // Prevent unused-switch warnings.
    wire unused;
    assign unused = &{1'b0, SW[16:8]};

endmodule