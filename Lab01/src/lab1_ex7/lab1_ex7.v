module lab1_ex7(SW, KEY, LEDG, LEDR);

    input  [17:0] SW;
    input  [3:0]  KEY;
    output [7:0]  LEDG;
    output [17:0] LEDR;

    assign LEDR = SW;

    // 16 data inputs D0..D15 = SW[15:0]
    // Select S0..S3 = KEY0..KEY3. The push buttons are active-low, so they are
    // inverted here: pressing a button gives 1, releasing it gives 0.
    wire [3:0] sel;
    assign sel = ~KEY;

    mux16_structural DUT(
        .d(SW[15:0]),
        .s(sel),
        .y(LEDG[0])
    );

    assign LEDG[7:1] = 7'b0000000;

endmodule
